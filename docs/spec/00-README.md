# yfmp: your fav music player, specification 1.0

The index of the specification: what yfmp is, its documents, decisions and words.

Status: **approved for build**. Planning sessions ran up to 2026-12-04; implementation starts after the weekly reset.
Owner: qa-p1. Repo (to create): `qa-p1/yfmp`, public, MIT.

yfmp is a free, independent music player for Android, iOS, Windows, Linux and macOS. It is a
fresh Flutter app inspired by ANM Player; no ANM code or data is carried over. It streams and
downloads from YouTube Music, plays your own files, and (optionally) syncs one person's
devices through **their own** free Supabase project, with live "Connect"-style control between
devices. It costs the developer $0 to run: no servers, no telemetry, no paid services.

## Documents

- [`01-product.md`](01-product.md): Vision, principles, scope, full feature list, platform matrix, non-goals.
- [`02-design-system.md`](02-design-system.md): Brand, colour, artwork tinting, type, spacing, icons, motion, components, app icon, accessibility.
- [`03-screens.md`](03-screens.md): Information architecture, layouts per form factor, every screen and its states, gestures, shortcuts, copy rules.
- [`04-behaviour.md`](04-behaviour.md): Playback, queue, sound, lyrics, downloads, own files, recommendations, insights, platform features, settings with defaults.
- [`05-architecture.md`](05-architecture.md): Stack, packages, project layout, layers, engine modules, audio engine, networking, errors, logging, performance budgets.
- [`06-data-model.md`](06-data-model.md): Local database (drift) and Supabase schema, IDs, indexes, migrations.
- [`07-sync-connect.md`](07-sync-connect.md): Bring-your-own Supabase setup, auth, security, sync algorithm, Connect protocol.
- [`08-quality-release.md`](08-quality-release.md): Code standards, testing, CI/CD, builds per platform, signing, updates, licences.
- [`09-milestones.md`](09-milestones.md): Milestones, acceptance criteria, spikes, risk register, definition of done.
- [`10-performance-and-polish.md`](10-performance-and-polish.md): **Binding** speed, smoothness and size targets, rendering/animation rules, benchmarks and regression gates, dependency policy, papercuts we never ship, reliability, backup and restore.

Rules for reading: **MUST** = required for v1. **SHOULD** = required unless a spike proves it
impossible (record the reason in the decisions log). **LATER** = explicitly out of v1.

## Decisions log

- **D1, Approach**: New app from scratch in Flutter; not a port of ANM's React/Python code.
- **D2, Name**: yfmp: Your Fav Music Player.
- **D3, Repo**: New public repo `qa-p1/yfmp`, MIT licence (free CI on public repos).
- **D4, Accounts**: One person per account, across their own devices. Sharing an account is the user's risk; we don't design for it.
- **D5, Backend**: Supabase, **brought by the user** (their own free project). The developer runs nothing.
- **D6, Supabase setup**: Guided: one-time personal access token, used in memory then discarded.
- **D7, Look**: Apple Music-inspired (artwork-led, big bold titles, light and dark), with its own identity; no button-for-button copying.
- **D8, Accent**: Marigold `#F5A524` (dark) / `#9A5B00` text-on-light. Explicitly not violet/blue "AI" gradients.
- **D9, Typeface**: Inter (bundled, OFL).
- **D10, Icons**: Phosphor (MIT): Regular, Fill for active, Bold for small sizes.
- **D11, Phone nav**: Home · Search · Library · You. Desktop: same items in a sidebar.
- **D12, Audio engine**: libmpv via `media_kit` (audio-only libs) on all 5 platforms; two decks for crossfade.
- **D13, Extras in v1**: Crossfade, Android Auto, home-screen widgets, your own music files.
- **D14, Desktop extras**: Tray + media keys, mini player window, command palette, Discord status.
- **D15, ANM import**: None. yfmp starts clean.
- **D16, First run**: Welcome → optional artist picks → in. Sync etc. offered later.
- **D17, Language**: English only, every string in ARB files (translation-ready).
- **D18, Google sign-in**: Never. YT Music playlists come in by pasting a public/unlisted link.
- **D19, Platforms**: All 5 in v1; macOS best-effort (built and smoke-tested in CI only).
- **D20, Updates**: In-app updater (Android/Windows/Linux install; iOS via SideStore source; macOS opens download).
- **D21, Sync scope**: Everything personal; downloads, caches and audio output stay per device.
- **D22, Connect**: Live remote control and playback handoff via Supabase Realtime.
- **D23, Recommendations**: YouTube Music (charts, radio, related) + on-device mixes from your history.
- **D24, Spec location**: Written in the planning session; committed to `docs/spec/` when the repo is created.
- **D25, Framework**: Flutter confirmed over native Rust UI (mobile maturity and OS integration); Flutter ≥ 3.47 so Impeller renders on all 5 platforms.
- **D26, Performance**: Speed, smoothness and size are release-blocking numbers measured by benchmarks on every PR and milestone (`10`).
- **D27, Lightness**: Dependency cap (35 direct runtime packages), size gates, no package for what we can write in < 150 lines.
- **D28, Local backup**: Backup and restore to a file is a v1 feature (ANM parity), independent of sync.

## Glossary

- **InnerTube**: YouTube's internal JSON API used by its own apps (`youtubei/v1/...`).
- **Deck**: one libmpv player instance. yfmp owns two (A/B) to crossfade.
- **Context**: what a track was started from (album, playlist, artist, search, mix, radio).
- **Up next**: tracks the user explicitly queued; they play before the rest of the context.
- **HLC**: hybrid logical clock, an ordering timestamp that tolerates device clock skew.
- **Tombstone**: a row marked `deleted` so the deletion syncs.
- **BYO Supabase**: the user's own Supabase project, connected with its URL and publishable key.
