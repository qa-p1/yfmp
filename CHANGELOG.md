# Changelog

Every user-noticeable change adds one line under `## Unreleased`:
`- **Short title**: One plain sentence.` Releases rename that heading to the version.

## 0.6.1 - 2026-12-29

- **Songs play on the first tap**: YouTube often hands out a link that does not work and a good one a moment later; yfmp now asks again by itself instead of saying the song can't be played and skipping it. This goes for search, albums, playlists, the queue, radio and downloads.
- **Retry really retries**: Trying a song again right after it failed no longer trips over what the first try left behind.
- **Long YouTube playlists are whole**: Opening, saving, playing or downloading a playlist from YouTube gets all of its songs, not only the first 100.
- **Previous finds its way back**: Going back into another album or past a song you queued no longer skips songs or loses your place in the list.
- **Undo in the queue**: A song you removed comes back where it was, not at the end.
- **Mobile data quality works**: The setting Streaming on mobile data is now used when the phone is not on Wi-Fi.
- **Downloads don't get stuck**: One that stops receiving is tried again, one that waited for another try goes on after a restart, and Pause all pauses those too.
- **Sync survives a start without internet**: yfmp no longer asks you to sign in again, and what you change offline reaches your other devices.
- **Home catches up**: After opening yfmp offline, Home keeps your Quick picks and refreshes as soon as the internet is back.
- **Search remembers and keeps loading**: A song you open from Search can always be played from Recent later, and a hiccup no longer ends the list of results.
- **A fair streak**: Your listening streak no longer shows 0 every morning until you play something.

## 0.6.0 - 2026-12-25

- **Crossfade keeps playing**: Music no longer stops at the end of a song with crossfade on, also when the next song is slow to load, does not play or is very short.
- **Pause works in a crossfade**: Pausing while two songs overlap really pauses, and playing goes on from there.
- **Search plays what you like**: A song from Search is followed by about 20 similar songs that suit your taste, not by slowed, sped up or cover versions of the same song.
- **A tidy queue**: Playing another song from Search replaces the similar songs of the last one, instead of adding 50 more each time; songs you queued yourself stay.
- **Media keys on Windows**: Play, pause and skip from the keyboard and the Windows media panel work again.
- **Next skips one song**: Pressing Next near the end of a song no longer jumps over the song after it.
- **The music comes back by itself**: After a call, a reel, Siri, a lost connection or anything else that stops the sound, yfmp goes on where it was; only your own pause, the sleep timer or pulling out the headphones keep it quiet.
- **No lost queue**: When the device gives no sound for a while, yfmp waits and keeps the song, instead of running through the whole queue in silence.
- **Skip as fast as you like**: Pressing Next many times in a row no longer leaves yfmp loading forever, and the song you stop at starts sooner.
- **Jumps land**: Moving to another place in a song works right after it starts, and starts at once also in parts that are not loaded yet.
- **Pause while loading**: Pausing before a song has started really pauses it.
- **Listening time that keeps up**: The minutes on the You page and the History list follow the music while the app is open.
- **Menus always do what they say**: Play, Download, Add to playlist, Go to artist and the rest work even when the list behind the menu has changed meanwhile.
- **Headphones out**: Music pauses when headphones are pulled out or disconnect.
- **No crash on Macs**: Changing the size of the window can no longer close yfmp on a Mac.

## 0.5.0 - 2026-12-22

- **A new look**: yfmp now shares its design with the other yf apps: the yfmp. wordmark, the Bricolage typeface, orange buttons, rounder cards and calmer colours in both light and dark. The player and lyrics keep their layout.
- **See the song move**: The mini player fills with a wave in the cover's colour as the song plays.
- **Orange by default**: Marigold is the standard accent; crimson and the others are still in Settings, Appearance.
- **Home knows your artists right away**: Picking artists on first run now reloads Home at once instead of showing random songs for up to half an hour.
- **Settings change every time**: Changing the same setting twice in a row, like light and then back to dark, now takes effect both times.
- **Right numbers in Insights**: Listening time by day and hour no longer loses up to a minute per song, and the busiest day is never one with 0 minutes.
- **No empty albums**: When YouTube sends an empty page, yfmp asks again and then says what happened, instead of opening an album with 0 songs and remembering it for hours.
- **Artist photos look right**: Photos no longer have a line across them, aren't washed out in light mode, and show the face in wide windows.
- **Readable queue**: Artist names and icons in the queue are readable on bright covers.
- **Lists line up**: Songs in playlists, history and search start at the same edge as their headings.

## 0.4.0 - 2026-12-19

First stable release. Everything from the 0.3 betas, plus a full bug hunt:

- **Faster Search**: Moods and genres are gone from Search; loading all their covers made the screen lag.
- **Clear offline screens**: Home and the artist picker say when YouTube can't be reached and offer Try again, instead of an empty page or a prompt to search.
- **Errors show right away**: A page that can't load shows its error after one quick retry, not after 40 seconds of loading.
- **Lyrics come back**: A lookup that failed offline is no longer remembered as "no lyrics" for a week, and the lyrics page says when it couldn't connect.
- **Honest update check**: "You're up to date" only after a real check; Check automatically now works; turning betas off hides beta updates.
- **Playing from goes somewhere real**: Tapping it no longer opens a "mix was refreshed" page for Quick picks and other Home sections.
- **Readable queue**: The song that's playing is readable on every cover colour.
- **Radio stays put**: Starting something else while a radio loads no longer adds the radio's songs to your new queue.
- **Steadier playback**: Fixed a crash when the next song was lined up for gapless play.
- **Settings tidied**: No more card inside a card in Storage, Sync and Library.
- **Smaller fixes**: One More button on playlists, Alt + Left goes back on desktop, charts show a loading state, Today's pick names your country, and a few crashes when leaving screens mid-load.

## 0.3.2-beta.1 - 2026-12-18

- **A Home that's about you**: Your picks and mixes, Quick picks, Jump back in, New from your artists, Because you play an artist you like, Artists you might like and Forgotten favourites, each with a line saying why it's there. Trending albums, regional charts and YouTube's generic shelves are gone from Home.
- **Home learns your order**: Sections you play from move up, Quick picks stays first, and sections you haven't touched in three weeks wait behind Show more.
- **A good start before you've played anything**: Quick picks and Picked for you start from the artists you follow or picked, every one of them now, and with nothing to go on Home offers artists to start with.
- **Today's picks you can flip through**: Today's pick card now has arrows to move between the day's picks instead of an X, and the top row adds a radio of the artist you play most and a Liked songs shuffle.
- **A Search worth opening**: Recent searches show once each (no more Harvey and harvey), swipe to remove one, and the pin and X buttons are gone. Below them: your artists, chart cards and moods shown through real playlist covers instead of flat colour tiles.
- **Playlist suggestions you can refresh**: Suggestions follow the playlist's newest songs, change as soon as you add one, and a refresh button brings new ones.
- **Icons-only tab bar**: The floating tab bar shows just icons. Names stay for screen readers and show on long press.
- **One way into Settings**: The gear on the You page is gone; the Settings row stays.
- **No page showing through**: Opening Insights, Settings and other pages from You no longer shows the previous page behind the new one while it slides in.
- **Centred playlist and album headers**: The cover, title and buttons on playlist, album and mix pages sit in the middle of the screen.
- **Underlines only in the player**: Artist and album names are underlined in the mini and full player only, not in every song row.

## 0.3.0-beta.3 - 2026-12-18

- **No white flash at launch**: The launch screen is the app's dark colour on Android and iPhone.
- **Beta updates show up**: The update check now sees new beta builds instead of saying you're up to date.
- **Covers work offline**: Album art is saved on the device, and downloaded songs keep their covers.
- **Why a song won't play**: The full player says what went wrong, with Retry and Skip buttons.
- **Not interested**: Hide a song or a whole artist from Quick picks, autoplay and your mixes from their menus.
- **Easier to read grey text**: Small grey text is brighter in dark mode and darker in light mode.
- **Simpler settings**: Nine sections instead of thirteen. Updates and reset are in About, audio quality is in Playback, and the two automatic download settings are one.
- **Biggest text sizes fit**: The mini player and tab bar no longer overflow or cut off words at large system text sizes.
- **Lyrics simply glow**: The current line lights up instead of filling with colour word by word.
- **No surprise keyboard**: Opening Search no longer pops up the keyboard.
- **Artists always show**: Songs no longer show "Unknown artist" when the artist is known.
- **Precise taps in the mini player**: Artist and album names are underlined, only a tap on a name opens it, and artist or album pages opened from the player no longer come up blank.
- **Clear caches keeps your own covers**: Clearing caches no longer removes the covers of music files you added.

## 0.3.0-beta.2 - 2026-12-18

- **No more flash when opening a settings page**: The grey highlight that stayed lit while a page slid in is gone, and Settings uses the same large title and frosted bar as the rest of the app.
- **Softer presses everywhere**: Buttons, rows and cards shrink a little under your finger instead of flashing a ripple, and toggled icons like the heart pop in.
- **Playlist, Liked, mixes and mood pages**: Each sits on a glow from its own cover, with a bar that frosts over as you scroll and a moving marker on the song that's playing.
- **Rounded sheets and dialogs**: Every menu, picker and question opens as a rounded sheet or card with real buttons, and the main button stays off until you've typed what it needs.
- **History, Downloads, Insights, About and Sync setup**: Redone in the new look, with a tappable listening chart in Insights and progress rings on downloads.
- **Friendlier empty, loading and error screens**: Each has a title, a short line and one clear button, and loading placeholders shimmer.
- **Queue, Studio and Devices**: Shuffle and Repeat are pills at the top of the queue, dragged songs lift off the list, and sliders match the new look.
- **Toasts float above the tab bar**: Messages spring in as a pill above the tab bar and mini player, and you can swipe them away.
- **Lists ease in**: Songs and shelves cascade in once when a page loads; scrolling further just shows them.
- **Quick find redone**: Ctrl K opens a rounded search card with key hints at the bottom.
- **Search rows, sort menus and select marks**: Search results line up with song rows, sorting opens a sheet, and selecting songs shows round ticks.

## 0.3.0-beta.1 - 2026-12-18

- **A new look**: A dark design lit by soft colour from the song you're playing, a new typeface, and bigger, bolder pages throughout.
- **Floating tab bar and player**: The tab bar and mini player float above the page as frosted capsules, and the tab highlight springs to the tab you pick.
- **Straight to picking artists**: The welcome and "You're in" screens are gone; yfmp opens on a new artist picker with a Skip button.
- **Home rebuilt**: Today's pick and your mixes are big cards you swipe through, Quick picks page sideways in columns, and Jump back in is a row of tiles.
- **New artist page**: The artist's photo fills the top of the page with their name over it, then Play, Radio, Follow, a ranked Popular list and Fans also like.
- **Album and playlist pages**: The cover floats on a glow in its own colours.
- **Lyrics that move with the song**: The current line fills with colour as it is sung, and the next lines spring into place one after another.
- **Full player**: A big white play button, the cover eases back when paused, and a lyrics card shows the line being sung.
- **Settings in rounded groups**: Settings rows sit in rounded boxes with new toggles.
- **Search, Library and You redesigned**: Search has colour mood cards and a big top result, Library opens with your most-used lists as quick tiles above bigger rows, and You shows this week's listening in large type over rounded cards.

## 0.2.0-beta.2 - 2026-12-18

- **Songs play on iPhone, Android, Mac and Windows again**: The player on those systems lacks the sound filters yfmp asked for, so songs sat at 0:00; loudness levelling now goes through the player volume and the EQ uses only what every player has.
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
- **Folders catch up at launch**: Music folders are checked for changes made while yfmp was closed.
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

- **Streaming works again**: Songs play through to the end on every platform, because yfmp now asks YouTube the way ANM Player does and checks each stream link before playing it.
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

- **First beta**: yfmp plays YouTube Music on iPhone, Android, Windows, macOS and Linux with no account and no ads.
- **Apple Music–style player**: The full player sits on a slowly drifting blur of the cover, with big glowing synced lyrics you can tap to seek.
- **Home, Search and Library**: Charts, moods, mixes, quick picks, filtered search, liked songs, playlists, albums, artists and files on your device.
- **Studio**: Equalizer, speed, pitch, crossfade, gapless, loudness levelling, sleep timer and A–B repeat.
- **Downloads and offline mode**: Save songs for offline listening and keep playing from cache when the connection drops.
- **Local files**: Add music folders and play your own files next to streamed music.
- **Insights**: See your listening time, top songs, artists and streaks over any period.
- **Sync your library**: Optionally connect your own Supabase project to keep likes, playlists and history in step across devices.
- **Desktop extras**: Player bar, right panel, tray, media keys, keyboard shortcuts and a command palette (Ctrl/⌘ K).
- **Open links**: Paste or share a YouTube Music link, or open a `yfmp://` link, and it plays in yfmp.
- **Home screen widget**: Android shows what is playing on a home screen widget.
- **Stops after repeated failures**: If several songs in a row can't play, playback stops with a clear message instead of skipping forever.
