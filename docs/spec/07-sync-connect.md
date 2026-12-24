# 07 · Sync and Connect (bring your own Supabase)

How sync and Connect work.

yfmp works fully without sync. Sync is opt-in, per user, on **the user's own free Supabase
project**. The developer never sees, hosts or pays for anyone's data.

## 1. What the user needs

A free Supabase account and one project (free plan: 2 active projects per account, 500 MB
database, 1 GB storage, Realtime 200 concurrent connections and 100 messages/s, projects
pause after 7 days of low activity and can be restored with data intact). Verified against
Supabase docs on 2026-12-04; re-check limits during M4.

## 2. First-time setup (Settings → Sync & devices → Set up sync)

Each step is one screen with one action, plain language, and a "What is this?" expander.

1. **Intro**: "Sync keeps your library, playlists, likes, history and settings the same on all
   your devices, and lets them control each other. It uses your own free Supabase project, so
   your data stays yours." [Continue]
2. **Create a project**: "Sign up at Supabase (free) and create a project. Any name and region
   near you; save the database password somewhere, yfmp won't need it." [Open Supabase] [I've made one]
3. **Create an access token**: "In Supabase, open Account → Access Tokens and generate a token.
   yfmp uses it once to set things up and then forgets it." [Open token page] + paste field
   (validates prefix `sbp_` and length; shows/hides).
4. **Pick the project**: yfmp calls `GET /v1/projects`; list shows name, region and status.
   Projects not `ACTIVE_HEALTHY` show "Starting…" with auto-refresh every 5 s (new projects
   take a couple of minutes).
5. **Set up** (progress list, each line ticks):
   - Read the project's keys: `GET /v1/projects/{ref}/api-keys?reveal=true` → pick the
     `publishable` key (fallback: `legacy` anon key). Secret keys are never read or stored.
   - Apply migrations: for each bundled migration not yet applied
     (`GET /v1/projects/{ref}/database/migrations`), `POST …/database/migrations`
     `{name, query}` with an `Idempotency-Key` header.
   - Auth config: `PATCH /v1/projects/{ref}/config/auth` → `external_email_enabled: true`,
     `mailer_autoconfirm: true` (no confirmation email needed), `password_min_length: 10`,
     `disable_signup: false` (temporarily).
6. **Create your yfmp login**: email (any address they own; nothing is emailed) + password
   (≥ 10 chars, strength meter, show/hide). yfmp calls `auth.signUp` with the publishable key,
   then `PATCH …/config/auth {disable_signup: true}` so nobody else can ever sign up to this project.
7. **Name this device** (prefilled from the OS device name when the platform exposes it,
   else "iPhone", "Android phone", "Linux PC", "Windows PC", "Mac") → first sync runs (merge, never deletes) → done screen:
   "Add your other devices: open yfmp there and scan this code." [Show code]
8. The access token is dropped from memory. Stored in secure storage: project URL,
   publishable key, Supabase session (refresh token), device ID.

Failure handling: each call has a specific message (wrong token → "That token didn't work.
Generate a new one and paste it again."; network; project paused → "This project is paused.
Restore it in Supabase, then try again."). Setup is resumable: completed steps are detected
(migrations listed, signups disabled, user exists → go to sign-in).

**Manual fallback** ("I'd rather not use a token"): show the full SQL (copy button + "Open SQL
editor" link) and the three auth settings to change by hand, then ask for project URL +
publishable key and continue at step 6 (with a note to disable signups after creating the login).

## 3. Schema updates later

On every sync start the app reads `yfmp_meta.schema_version`.
- Equal or newer (within the app's supported range): continue.
- Older: sync pauses; You and Settings show "Your sync database needs a quick update" →
  the token flow (steps 3 and 5, migrations only), then resumes. Local use is unaffected.
- Newer than the app understands (another device updated first): sync continues for known
  tables if the schema is backward compatible (additive rule, 06 §4); the app asks to update itself.

## 4. Adding another device

- On a signed-in device: Settings → Sync & devices → **Add a device** shows a QR code and a
  text code. Payload: `yfmp://pair?v=1&u=<project URL>&k=<publishable key>` (the text code is
  the same thing base64url-encoded). It contains **no** password or session; the publishable key
  is designed to be public, and RLS + disabled signups protect the data.
- On the new device: Set up sync → "I already use yfmp sync" → scan QR (mobile) or paste code
  (desktop) → confirm project URL shown → enter email + password → name device → first sync.
- Signing out on a device removes its session and local sync state but **keeps** its local
  library (it simply stops syncing). "Disconnect sync" on all devices = sign out everywhere
  (`auth.signOut(scope: global)`). "Delete cloud data" deletes all `yfmp_*` rows for the user
  (with typed confirmation) and leaves local data intact.

## 5. Sync engine

### 5.1 Model
- Local DB is the source of truth for the UI. Sync never blocks the UI.
- Each local write to a synced table happens in one transaction with an **outbox** row and a
  fresh HLC (`hlc.dart`: `max(now, last.physical)` + counter; receiving a remote HLC advances
  the local clock).
- Conflict rule: **last writer wins per row by HLC** (server trigger enforces it; clients apply
  the same comparison). History is append-only (one writer per row). Play counts are derived
  from history, so they never conflict.
- Playlist order uses **fractional indexes** (base-62 strings, `fractional_index.dart`;
  generate between neighbours; if two devices insert at the same spot, ties break by item ID),
  so concurrent inserts and moves don't renumber or conflict.
- Deletions are tombstones (`deleted = true`); referenced tracks/albums/artists are kept until
  no personal row references them (local garbage collection, not synced).

### 5.2 Push
- Triggered 1.5 s after the last local change (debounce), on app pause/background, and on
  reconnect. Batches of ≤ 200 rows per table via PostgREST upsert
  (`on_conflict=user_id,id`, `Prefer: resolution=merge-duplicates,return=minimal`).
- Success → delete those outbox rows. Failure → keep, exponential backoff (2 s … 5 min) with jitter.
- After a successful push, broadcast `{"type":"nudge"}` on the Connect channel so other
  devices pull immediately.

### 5.3 Pull
- Per table: `select * from yfmp_<t> where server_seq > :cursor - 100 order by server_seq limit 500`
  (the 100-step overlap covers transactions that committed out of sequence order; applying is
  idempotent because of HLC comparison). Loop until fewer than 500 rows.
- Triggers: app start, resume to foreground, nudge received, every 5 min while in foreground,
  and before showing "Continue on this device".
- Apply in a local transaction: incoming row wins if `incoming.hlc > local.hlc` (and no newer
  outbox entry for that row exists), then advance the cursor to the max seq seen.

### 5.4 First sync (merge)
Union of local and remote: all rows are pushed and pulled; LWW resolves same-ID rows. Likes,
saves and follows are naturally deduplicated by key. Two playlists with the same name are
**not** merged (both kept; user can delete one).

### 5.5 Health and limits
- Status line: "Synced just now / 5 min ago", "Waiting for connection", "Sync paused: …".
- Paused project (Supabase returns errors for paused projects): `syncPaused` with "Open
  Supabase" button; retry every 30 min and on demand. Daily use keeps the project active.
- 429 / quota errors: `syncLimit`, back off 15 min.
- Auth refresh failure: `syncAuth` → sign-in sheet (email prefilled).
- Settings shows "Last 10 sync events" (time, pushed/pulled counts, errors) for troubleshooting.

## 6. Connect (devices controlling each other)

Transport: Supabase Realtime **private** channel `yfmp:<user_id>` (authorized by the RLS
policies on `realtime.messages`, 06 §4). Every signed-in, running yfmp instance joins it.

### 6.1 Presence
Each device tracks presence state (sent on change, and at least every 20 s while playing):
```json
{ "device": "<id>", "name": "Linux PC", "platform": "linux", "app": "1.0.0",
  "playing": true, "track": {"id": "yt:…", "title": "…", "artists": "…", "art": "https://…"},
  "positionMs": 81234, "positionAt": 1733330000123, "durationMs": 221000,
  "volume": 80, "shuffle": false, "repeat": "off", "queueVersion": 17, "canBeTarget": true }
```
Remote progress is interpolated from `positionMs` + (now − `positionAt`) while playing.
Mobile devices in the background stay present while playing (the app process is alive);
otherwise they drop out and show as "Last seen …" from the `devices` table.

### 6.2 Commands (broadcast event `cmd`)
```json
{ "id": "<uuid>", "from": "<device>", "to": "<device>", "type": "play|pause|toggle|next|previous|seek|setVolume|setShuffle|setRepeat|playContext|enqueue|transfer|getQueue",
  "args": { … }, "at": 1733330000123 }
```
- Target executes through the same `PlaybackController` intents and replies with `ack`
  `{id, ok, error?}` within 2 s; the controller UI shows a spinner on the pressed control until
  ack (timeout → toast "Couldn't reach Linux PC.").
- Commands older than 10 s or not addressed to the device are ignored; duplicates (same `id`) ignored.
- `getQueue` returns the queue (≤ 500 IDs) for the remote queue view.

### 6.3 Handoff ("Play on…" / "Continue on this device")
1. Source sends `transfer` to target with the snapshot (queue IDs, index, context, position,
   shuffle seed, repeat, speed).
2. Target loads it, pre-buffers, starts at `position + (now − at)`, acks.
3. Source pauses on ack (not before), so there's no silent gap if the target fails.
"Continue on this device" without the source online uses `playback_snapshots` (synced),
paused at the saved position.

### 6.4 Remote mode UI
When the target is another device: mini/full player show the remote state with "Playing on
<device>", controls send commands, the volume slider controls remote volume, lyrics/queue views
read from the remote's track/queue. Local audio is paused. "Play here" switches back.

### 6.5 Limits and safety
- Message rate: presence ≤ 1 per 2 s per device (well under the free plan's limits); commands
  are user-driven.
- Only devices signed into the same Supabase user can join the channel (RLS on topic).
