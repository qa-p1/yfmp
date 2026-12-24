# 09 · Milestones, spikes and risks

The milestones, spikes, risks and what "done" means.

> **Status (0.1.0-beta.1):** the owner asked for the app in one pass, so M0–M4 were built
> together rather than milestone by milestone. Device spikes (S2, S3, S8, S10) and the CI jobs
> that need recorded baselines are still open; see `docs/decisions.md`.

Work happens in this order. A milestone is done only when every acceptance item passes and the
definition of done (§4) holds. Each milestone ends with a pre-release build (`-beta.N`) the
owner installs on their own devices.

## M0 · Foundations and spikes

**Build:** repo `qa-p1/yfmp` (public, MIT), Flutter app skeleton for 5 platforms, CI
(`ci.yml`, `build.yml`), design tokens + theme + Inter + Phosphor, `AppFailure`, logger,
drift DB skeleton, `docs/spec/` committed, `AGENTS.md`, `CHANGELOG.md`, icon pipeline.

**Spikes** (throwaway branches; results written to `docs/spikes.md`; any failure updates the
spec before M1):

- **S1, Dart InnerTube port works**
  - Pass when: Search + album + player resolve (IOS, ANDROID clients) return playable audio formats on Linux.
- **S2, libmpv on iPhone via SideStore**
  - Pass when: Unsigned IPA plays a stream through the loopback proxy; keeps playing with screen locked for 10 min; lock-screen controls via audio_service; **advances to the next track while locked**.
- **S3, libmpv on Android**
  - Pass when: Same as S2 on a physical phone + Android Auto browse root visible in the Desktop Head Unit.
- **S4, Two decks + filters**
  - Pass when: Equal-power crossfade without clicks; changing the `af` chain mid-song causes no dropout on Android, iOS and Linux.
- **S5, BYO Supabase automation**
  - Pass when: From the Linux app: token → list projects → keys → migrations → auth config → sign-up → disable signups → RLS blocks a second user; Realtime private channel delivers a message between two app instances.
- **S6, Size and licences**
  - Pass when: APK/IPA/desktop sizes with `media_kit_libs_audio` recorded; libmpv/FFmpeg licence of each prebuilt identified with source links.
- **S7, Loudness data**
  - Pass when: `playerConfig.audioConfig.loudnessDb` present for IOS/ANDROID player responses (else normalization uses `dynaudnorm` only).
- **S8, iOS extension under SideStore**
  - Pass when: Widget extension installs (SideStore "keep extensions"), App Group shared data readable by the widget.
- **S9, Linux keyring fallback**
  - Pass when: Secure storage works on CachyOS/Hyprland with and without a Secret Service provider.
- **S10, Smoothness baseline**
  - Pass when: Empty shell with tab bar, blurred mini player and a 10k-row list: 120 Hz confirmed on the owner's iPhone (Performance HUD), refresh mode on the Android test phone, blur cost measured on R2/R3 (fallback threshold set), benchmark harness and baselines committed.

**Accept:** CI green on all 5 build targets (empty app runs smoke test); spikes S1–S5 and S10
pass or the spec is amended with an agreed alternative; `bench`, `size` and `deps` CI jobs
running with committed baselines from day one.

**Every milestone from M1 on also requires:** benchmarks green against baseline, the
milestone's screens/services meeting `10` §2 targets on the reference devices available, the
papercuts list checked for what was built, and the cleanup pass (`10` §11) done.

## M1 · Engine

YouTube module (all endpoints in 04 §12–14, remote config), lyrics, stream proxy + cache,
PlaybackController with queue/shuffle/repeat/autoplay/gapless/crossfade/filters/speed/sleep
timer/A–B/bookmarks, history and play counting, downloads, local files import/scan, mixes,
insights, settings repository, media session on mobile + desktop adapters (headless parts).

**Accept:**
- All unit/parser/DB/audio tests in 08 §3 for these modules pass; engine coverage ≥ 85%.
- A debug "engine console" screen (hidden behind a 7-tap on About during development, removed
  for 1.0) can search, play, queue, download, and show state on all 5 platforms.
- Tap-to-audio within budget on Wi-Fi on Linux and Android.

## M2 · Core UI

Shell for compact/medium/expanded; onboarding; Home; Search; Library (all tabs); Album, Artist,
Playlist (own/YouTube), Mix, Smart lists; mini/full player, lyrics view + editor, queue,
Studio; desktop player bar + right panel + full-screen player; You; Insights; Downloads;
Settings (all sections except Sync); context menus; multi-select; toasts; offline mode; error
states; keyboard shortcuts; command palette.

**Accept:**
- Every screen in 03 exists with all states, matches 02 (golden review signed off by the owner
  on the first light+dark phone and desktop sets).
- Widget tests: all states, text scale 2.0, accessibility guidelines.
- Integration flow (08 §3) green on Linux.
- Owner uses it daily on iPhone + Linux for a week without blocking issues.

## M3 · Platform integration

Lock screen / notification / Bluetooth metadata polish; Android Auto; Android and iOS widgets;
desktop tray, close-to-tray, media keys, MPRIS/SMTC/macOS Now Playing, mini player window,
global shortcuts (opt-in), launch at startup, Discord status; local files UI (mobile import,
desktop folders, drag and drop onto the window).

**Accept:** release checklist (08 §8) items for these features pass on real devices
(Android phone + DHU, iPhone, Linux, Windows).

## M4 · Sync and Connect

Setup flow (guided + manual), migrations runner, sign-in/out, add device (QR/code), sync
engine (outbox, push, pull, merge, tombstones GC, covers storage), status/health UI, schema
update flow, Connect presence, remote control, handoff, "Continue on this device".

**Accept:**
- SQL tests (RLS, LWW, storage) green; sync unit tests (merge, HLC, fractional index, idempotent
  pull with overlap) green.
- Two-device scenario tests (two app instances on Linux CI against a real throwaway Supabase
  project is **not** possible for free in CI; instead against Postgres + PostgREST + Realtime
  containers from the Supabase CLI's docker images, if they run within GitHub's free runner limits;
  otherwise a fake server implementing the same contract) cover: offline edits on both → reconnect
  → converge; playlist reorder on both → deterministic order; like/unlike race → latest wins.
- Manual: owner sets up sync from zero with only the in-app guide on their own Supabase, adds
  iPhone by QR, Connect controls Linux from iPhone and hands off both ways.

## M5 · Release 1.0

In-app updater (Android/Windows/Linux AppImage/macOS/iOS source), `release.yml`, SideStore
source on gh-pages, licences/notices, README with screenshots and install guides per platform
(including SideStore, Android Auto unknown sources, Windows SmartScreen, macOS right-click
open), performance audit against budgets, accessibility audit, remove dev-only screens,
version 1.0.0.

**Accept:** full release checklist (08 §8) passes; budgets met or deviations documented and
accepted by the owner; no open "blocker" issues.

## Risk register

- **R1: YouTube changes InnerTube or blocks IOS/ANDROID clients**
  - Likelihood: High (it happens a few times a year).
  - Impact: Playback breaks.
  - Mitigation: Remote client config (05 §4.3) for version bumps without a release; daily canary; defensive parsers; ANM port parity lets fixes be cross-checked; add the WEB client with PO-token support only if both mobile clients die.
- **R2: `media_kit` maintenance slows (last release Dec 2025)**
  - Likelihood: Medium.
  - Impact: Bugs unfixed upstream.
  - Mitigation: Engine wraps it behind `Deck`; can fork media_kit (MIT) or swap the Deck implementation; spikes S2–S4 validate before building on it.
- **R3: iOS background playback with libmpv misbehaves (stops between tracks)**
  - Likelihood: Medium.
  - Impact: Core iOS experience.
  - Mitigation: Spike S2 first; fallback: AVPlayer-based Deck on iOS for playback (filters reduced on iOS), decided at end of M0.
- **R4: SideStore/free signing drops the widget extension or App Group**
  - Likelihood: Medium.
  - Impact: No iOS widget.
  - Mitigation: Spike S8; widget is optional on iOS if it fails (documented).
- **R5: Supabase free-plan terms change**
  - Likelihood: Low–medium.
  - Impact: Sync limits.
  - Mitigation: Sync behind an interface; LATER self-hosted Postgres/PocketBase adapter; app works fully offline.
- **R6: Users lose the Android signing key (owner)**
  - Likelihood: Low.
  - Impact: Updates require reinstall.
  - Mitigation: Offline backups of the keystore; documented in SECURITY.md.
- **R7: Linux distro variance (keyring, libmpv, Wayland/Hyprland quirks)**
  - Likelihood: Medium.
  - Impact: Desktop issues on the owner's machine.
  - Mitigation: AppImage bundles libmpv; keyring fallback (S9); test on CachyOS + Hyprland every milestone.
- **R8: libmpv licence (GPL) obligations**
  - Likelihood: Medium.
  - Impact: Legal hygiene.
  - Mitigation: S6 identifies licence; notices + source links per release.
- **R9: Scope size**
  - Likelihood: High.
  - Impact: Slips.
  - Mitigation: Milestone gates; every milestone produces a usable build; LATER list protects v1.
- **R10: Android Auto rejects sideloaded apps without the toggle**
  - Likelihood: Certain.
  - Impact: Setup friction.
  - Mitigation: In-app guide; test via DHU.
- **R11: Jank creeps in as features grow**
  - Likelihood: High.
  - Impact: "Smooth asf" lost.
  - Mitigation: Rendering rules (`10` §3), benchmarks on every PR with gates, Performance HUD on iPhone, cleanup pass per milestone.
- **R12: Bloat (dependencies, size, RAM)**
  - Likelihood: Medium.
  - Impact: Heavy app.
  - Mitigation: Dependency cap and validator, size gate, memory soak test.

## 4. Definition of done (every change)

- Matches the spec (or the spec was updated in the same PR with the reason).
- Formatted, analyzed with zero issues, custom checks pass.
- Tests added/updated at the right layer; coverage gates hold.
- All states handled (loading, empty, error, offline) with catalogue messages.
- Light/dark, compact/expanded, text scale 2.0, keyboard and screen reader checked.
- No new strings outside ARB; no literal design values.
- Changelog entry or `[no changelog]`.
- Follows the rendering, animation and responsiveness rules (`10` §3–7); no benchmark, size or
  dependency gate regressions; nothing from the papercuts list (`10` §13) introduced.
- No secrets, tokens or personal data in code, logs, fixtures or commits.
