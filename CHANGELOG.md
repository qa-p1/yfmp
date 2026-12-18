# Changelog

Every user-noticeable change adds one line under `## Unreleased`:
`- **Short title**: One plain sentence.` Releases rename that heading to the version.

## 0.3.0-beta.1 - 2026-12-18

- **A new look**: A dark design lit by soft colour from the song you're playing, a new typeface, and bigger, bolder pages throughout.
- **Floating tab bar and player**: The tab bar and mini player float above the page as frosted capsules, and the tab highlight springs to the tab you pick.
- **Straight to picking artists**: The welcome and "You're in" screens are gone; YFMP opens on a new artist picker with a Skip button.
- **Home rebuilt**: Today's pick and your mixes are big cards you swipe through, Quick picks page sideways in columns, and Jump back in is a row of tiles.
- **New artist page**: The artist's photo fills the top of the page with their name over it, then Play, Radio, Follow, a ranked Popular list and Fans also like.
- **Album and playlist pages**: The cover floats on a glow in its own colours.
- **Lyrics that move with the song**: The current line fills with colour as it is sung, and the next lines spring into place one after another.
- **Full player**: A big white play button, the cover eases back when paused, and a lyrics card shows the line being sung.
- **Settings in rounded groups**: Settings rows sit in rounded boxes with new toggles.
- **Search, Library and You redesigned**: Search has colour mood cards and a big top result, Library opens with your most-used lists as quick tiles above bigger rows, and You shows this week's listening in large type over rounded cards.

## 0.2.0-beta.2 - 2026-12-18

- **Songs play on iPhone, Android, Mac and Windows again**: The player on those systems lacks the sound filters YFMP asked for, so songs sat at 0:00; loudness levelling now goes through the player volume and the EQ uses only what every player has.
- **No more grey box on pages opened from You**: A card from the You page no longer stays drawn on top of About and the other pages you open from there.
- **Onboarding no longer crashes in the background**: Picking artists and leaving the screen quickly no longer logs an error.

## 0.2.0-beta.1 - 2026-12-17

- **Songs start much faster**: A song you haven't played before starts after one trip to YouTube instead of four, and the first sound comes from the first bytes that arrive.
- **Each song downloads once**: Streaming fetches the song in parallel pieces into the cache, so replays, seeks and skips back play from your device.
- **Ready before you tap**: Pressing or hovering a song gets it ready, and the next song in the queue is fetched ahead, so skips start straight away.
- **Fast seeking**: Jumping far into a song plays from there almost at once instead of waiting for everything before it.
- **Playback speed in About**: About shows how long your recent plays took from tap to sound.
- **Downloads are proper music files**: Downloaded songs are saved as .opus or .m4a with the title, artists, album, cover, lyrics and loudness written into the file, so other players show them correctly.
- **All your songs in one place**: The Songs view in Library now shows liked, downloaded and on-device songs together.
- **Library no longer looks empty**: Library shows your downloads and on-device songs even when you haven't liked or saved anything.
- **Folders catch up at launch**: Music folders are checked for changes made while YFMP was closed.
- **Download an artist's top songs**: Artist pages have a download button next to Play and Radio.
- **Smart downloads**: Settings can keep your 25, 50 or 100 most played songs downloaded, checked every few hours.
- **See what takes space**: Storage lists downloads by album with their size, and you can remove an album's downloads or all of them.
- **Export downloads**: On desktop, copy your downloads to any folder as Artist / Album / 01 Title for other players.
- **Swipe the cover to skip**: The artwork follows your finger, flies off when you swipe far enough, and the next cover slides in.
- **Pull the player down**: The full player follows your finger as you pull it down, rounds into a card, and springs back if you let go early.
- **A living backdrop**: Soft light in the cover's colours drifts slowly behind the player. It stays still when reduced motion is on.
- **Smoother song changes**: The title and artist fade across when the song changes.
- **Home works offline**: Without internet, Home shows your downloads and on-device songs instead of an empty page.
- **Quick picks that know you**: Quick picks lean toward songs and artists you play to the end and like, push down songs you skip in the first 30 seconds, and leave out what you played in the last 12 hours.
- **Smarter autoplay**: When your queue runs out, the radio that follows is ordered by your taste, skips songs from the last three hours, and spreads artists out so one rarely plays twice within four songs.

## 0.1.0-beta.2 - 2026-12-06

- **Streaming works again**: Songs play through to the end on every platform, because YFMP now asks YouTube the way ANM Player does and checks each stream link before playing it.
- **Faster streaming**: Songs start sooner and buffer faster, and skipping or seeking no longer leaves old downloads running in the background.
- **Downloads finish**: Downloads get a fresh link when YouTube rejects one, and songs you already streamed are saved straight from the cache.
- **Clearer download status**: Songs waiting to retry say "Retrying shortly" instead of looking paused.
- **Visible tab icons**: The selected tab's icon no longer disappears into its highlight.
- **New look**: Home, Search and the player follow ANM Player's design, with a crimson accent, a big "Listen now" hero, bordered song cards, ranked charts and a floating player bar.
- **No more banded backgrounds**: Fades that showed hard edges are gone from the player, album pages and lyrics.
- **Quick picks follow your listening**: Quick picks come from songs you played instead of repeating the Trending chart.
- **Shelves don't steal the scroll wheel**: The mouse wheel scrolls the page over album rows; arrows on hover or Shift+wheel scroll the row.
- **No more crash on Linux**: The app no longer crashes on distros whose mpv uses LuaJIT.
- **Much smoother**: The player no longer redraws the whole window many times a second while a song plays, and the player bar, cover background and lyrics drop their costly live blurs.
- **Menus open where you click**: Right-click menus on desktop appear at the pointer instead of off to the side.
- **Artist picker shows it's loading**: The first-run artist picker says it's finding popular artists instead of looking empty.
- **Toasts in the right place**: Messages sit just above the mini player instead of covering the page.

## 0.1.0-beta.1 - 2026-12-05

- **First beta**: YFMP plays YouTube Music on iPhone, Android, Windows, macOS and Linux with no account and no ads.
- **Apple Music–style player**: The full player sits on a slowly drifting blur of the cover, with big glowing synced lyrics you can tap to seek.
- **Home, Search and Library**: Charts, moods, mixes, quick picks, filtered search, liked songs, playlists, albums, artists and files on your device.
- **Studio**: Equalizer, speed, pitch, crossfade, gapless, loudness levelling, sleep timer and A–B repeat.
- **Downloads and offline mode**: Save songs for offline listening and keep playing from cache when the connection drops.
- **Local files**: Add music folders and play your own files next to streamed music.
- **Insights**: See your listening time, top songs, artists and streaks over any period.
- **Sync your library**: Optionally connect your own Supabase project to keep likes, playlists and history in step across devices.
- **Desktop extras**: Player bar, right panel, tray, media keys, keyboard shortcuts and a command palette (Ctrl/⌘ K).
- **Open links**: Paste or share a YouTube Music link, or open a `yfmp://` link, and it plays in YFMP.
- **Home screen widget**: Android shows what is playing on a home screen widget.
- **Stops after repeated failures**: If several songs in a row can't play, playback stops with a clear message instead of skipping forever.
