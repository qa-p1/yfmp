# 06 · Data model

## 1. Identity

| Entity | ID format | Example |
| --- | --- | --- |
| YouTube track | `yt:<videoId>` | `yt:dQw4w9WgXcQ` |
| YouTube album | `yt:<browseId>` | `yt:MPREb_abc…` |
| YouTube artist | `yt:<channelId>` | `yt:UCxyz…` |
| YouTube playlist (reference) | `ytpl:<playlistId>` | `ytpl:PLabc…` |
| Local track (desktop) | `local:<sha1(abs path)>` | |
| Local track (mobile) | `local:<uuidv7>` | |
| Local album / artist | `localalb:<sha1(norm album + album artist)>` / `localart:<sha1(norm name)>` | |
| YFMP rows (playlists, items, history, bookmarks, presets, queues, devices) | UUIDv7 (time-ordered) | |
| Device | UUIDv7 generated on first launch, stored locally | |

Normalization for local grouping: lowercase, Unicode NFKD without diacritics, trimmed,
collapsed whitespace, "The " prefix kept.

## 2. Sync columns (every synced table)

| Column | Type | Meaning |
| --- | --- | --- |
| `hlc` | text | Hybrid logical clock of the last change: `<ms since epoch 13 digits>-<counter 4 hex>-<device id short 8>`, lexicographically ordered |
| `deleted` | bool | tombstone |
| `updated_by` | text | device ID of the last writer |
Server adds `user_id uuid` (default `auth.uid()`) and `server_seq bigint` (trigger-assigned).

## 3. Local database (drift)

Synced tables (S), local-only (L). All timestamps UTC milliseconds (int).

**S `tracks`**: metadata for any track referenced by personal data
`id pk, source ('yt'|'local'), title, artists_json [{id,name}], album_id?, album_title?, duration_ms?,
artwork_url?, explicit bool, year?, track_no?, disc_no?, loudness_db?, local_device_id?
(owning device for local files), local_rel_path? (desktop), codec?, bitrate?, + sync cols`
Index: `(album_id)`, FTS5 virtual table `tracks_fts(title, artists, album_title)`.

**S `albums`**: `id pk, title, artists_json, year?, type ('album'|'single'|'ep'), artwork_url?, track_count?, + sync`
**S `artists`**: `id pk, name, thumbnail_url?, + sync`

**S `likes`**: `track_id pk, liked_at, + sync` (Favorites / Liked songs)
**S `saved_tracks`**: `track_id pk, saved_at, + sync` (saved without liking, e.g. from downloads/adds)
**S `saved_albums`**: `album_id pk, saved_at, pinned_at?, + sync`
**S `followed_artists`**: `artist_id pk, followed_at, pinned_at?, + sync`

**S `playlists`**: `id pk, name, description?, cover_mode ('auto'|'custom'), cover_object? (storage path),
source_ref? ('ytpl:…'), source_synced_at?, pinned_at?, created_at, + sync`
**S `playlist_items`**: `id pk, playlist_id, track_id, position text (fractional index), added_at, + sync`
Index: `(playlist_id, position)`, `(track_id)`.

**S `history`**: `id pk, track_id, started_at, ms_played, counted bool, context_type?, context_id?, device_id, + sync`
Index: `(started_at)`, `(track_id, started_at)`.

**S `lyrics_edits`**: `track_id pk, kind ('plain'|'lrc'), text, + sync`
**S `bookmarks`**: `id pk, track_id, position_ms, label?, created_at, + sync`; index `(track_id)`
**S `eq_presets`**: `id pk, name, gains_json [10], preamp_db, created_at, + sync`
**S `saved_queues`**: `id pk, name, track_ids_json, created_at, + sync`
**S `search_history`**: `id pk, kind ('query'|'track'|'album'|'artist'|'playlist'), value, label, at, + sync`
**S `taste_seeds`**: `artist_id pk, name, + sync`
**S `settings_synced`**: `key pk, value_json, + sync` (keys marked "yes" in 04 §18)
**S `devices`**: `id pk, name, platform, app_version, last_seen_at, + sync`
**S `playback_snapshots`**: `device_id pk, track_id?, position_ms, queue_json (≤ 500 ids + context), shuffle, repeat, at, + sync`
(for "Continue on this device" and Connect bootstrap)

**L `settings_device`**: `key pk, value_json`
**L `queue_state`**: single row: current queue, index, position, shuffle seed, context
**L `downloads`**: `track_id pk, state, progress, bytes_total?, bytes_done, file_path?, format, quality, error_code?, retries, created_at, updated_at`
**L `stream_cache`**: `track_id pk, file_path, bytes, complete bool, last_access_at`
**L `lyrics_cache`**: `track_id pk, kind, text?, provider, fetched_at, not_found bool`
**L `artwork_palettes`**: `url pk, seed_argb, chroma, computed_at`
**L `yt_cache`**: `key pk, json, fetched_at, ttl_ms` (Home, albums, artists, playlists for offline/instant paint)
**L `resolved_streams`**: `track_id pk, url, client, itag, mime, bitrate, content_length, expires_at`
**L `local_folders`** (desktop): `path pk, added_at, last_scan_at`
**L `local_files_index`**: `track_id pk, path, size, mtime`
**L `mixes`**: `id pk ('on_repeat'|'forgotten'|'daily_1..3'|'discover'|'picked'), title, track_ids_json, built_for_date`
**L `insights_cache`**: `period pk, json, computed_at`
**L `outbox`**: `seq pk autoinc, table_name, row_id, payload_json, hlc, attempts, enqueued_at`
**L `sync_state`**: `table_name pk, cursor bigint, last_pull_at`
**L `kv`**: misc flags (onboarding done, dismissed cards, last update check, remote config cache, visitor data)

Drift migrations: one `schemaVersion` integer; every migration has a test that opens a
database file from the previous version (stored in `test_fixtures/db/vN.sqlite`) and migrates it.

## 4. Supabase schema (user's own project)

All tables in `public` with prefix `yfmp_` (so YFMP can share a project with other things).
Columns mirror the synced local tables, plus `user_id` and `server_seq`.

```sql
-- 0001_init.sql (excerpt; full file lives in supabase/migrations/)
create sequence if not exists yfmp_seq;

create table if not exists yfmp_meta (
  key text primary key,
  value text not null
);
insert into yfmp_meta(key, value) values ('schema_version', '1')
  on conflict (key) do update set value = excluded.value;

create table if not exists yfmp_playlists (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id uuid not null,
  name text not null check (char_length(name) between 1 and 100),
  description text check (char_length(description) <= 300),
  cover_mode text not null default 'auto',
  cover_object text,
  source_ref text,
  source_synced_at bigint,
  pinned_at bigint,
  created_at bigint not null,
  hlc text not null,
  deleted boolean not null default false,
  updated_by text not null,
  server_seq bigint not null default nextval('yfmp_seq'),
  primary key (user_id, id)
);
create index if not exists yfmp_playlists_seq on yfmp_playlists (user_id, server_seq);
-- … same pattern for every synced table in §3 …

-- Last-writer-wins guard + sequence stamping, shared by all synced tables
create or replace function yfmp_lww() returns trigger language plpgsql as $$
begin
  if tg_op = 'UPDATE' and new.hlc <= old.hlc then
    return null;                      -- older or equal change: ignore silently
  end if;
  new.server_seq := nextval('yfmp_seq');
  new.user_id := auth.uid();          -- never trust the client's user_id
  return new;
end $$;
create trigger yfmp_playlists_lww before insert or update on yfmp_playlists
  for each row execute function yfmp_lww();

-- Row level security: only the signed-in owner
alter table yfmp_playlists enable row level security;
create policy yfmp_own on yfmp_playlists for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
alter table yfmp_meta enable row level security;
create policy yfmp_meta_read on yfmp_meta for select to authenticated using (true);

-- Realtime authorization for private Connect channels
create policy yfmp_connect_read on realtime.messages for select to authenticated
  using (realtime.topic() = 'yfmp:' || auth.uid()::text);
create policy yfmp_connect_write on realtime.messages for insert to authenticated
  with check (realtime.topic() = 'yfmp:' || auth.uid()::text);

-- Custom playlist covers
insert into storage.buckets (id, name, public) values ('yfmp-covers', 'yfmp-covers', false)
  on conflict (id) do nothing;
create policy yfmp_covers on storage.objects for all to authenticated
  using (bucket_id = 'yfmp-covers' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'yfmp-covers' and (storage.foldername(name))[1] = auth.uid()::text);
```

Rules:
- Migrations are **additive** (new tables/columns with defaults). Destructive changes need a
  two-release plan. Each migration is applied through the Management API migrations endpoint
  with a name `yfmp_000N_<slug>`, so the project's migration history shows them.
- App version N reads schema ≥ N's minimum; if the project's `schema_version` is lower, sync
  pauses with `syncSchemaOld` and offers the update flow (07 §3).
- A database test in CI (Postgres service container + `auth.uid()` shim) applies all migrations
  and checks: RLS isolation between two fake users, LWW trigger behaviour (older HLC ignored,
  newer applied, seq increases), tombstones, storage policy path rule.

## 5. Size estimates (free plan: 500 MB DB)

| Data | Row size | Volume | Yearly |
| --- | --- | --- | --- |
| history | ~220 B | 60 listens/day | ~4.8 MB |
| tracks metadata | ~500 B | 5,000 tracks | 2.5 MB total |
| playlists + items | ~150 B | 5,000 items | 0.75 MB |
| everything else | | | < 1 MB |
Comfortably under 1% of the free plan per year. Tombstones older than 90 days are purged by
the client after a successful full sync (all devices have pulled past them, checked via
`devices.last_seen_at`; devices unseen for 90 days are excluded from the check).
