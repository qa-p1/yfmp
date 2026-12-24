# Working on yfmp

The rules for working on the code and the docs of yfmp.

Read `docs/spec/` first (00-README is the index), then `docs/decisions.md` for where the code
deliberately differs from it.

## Rules

- Layers: `lib/core` (design + shared), `lib/data` (drift, repositories), `lib/engine`
  (no Flutter UI imports), `lib/features` (screens). `tool/check_imports.dart` enforces this, no
  `print` outside `lib/core/logging/log.dart`, and `TODO(#issue)` only.
- State is Riverpod 3 without code generation. Widgets read state and send intents; logic lives in
  engine/data.
- Errors are `AppFailure` subclasses with a code and a plain message in `core/errors/messages.dart`.
- Work in `Isolate.run` must call top-level functions: a closure in an instance method captures
  `this` and fails with "object is unsendable".
- Format with `dart format` (page width 200 is set in `analysis_options.yaml`).
- Every user-noticeable change adds `- **Short title**: One plain sentence.` under
  `## Unreleased` in `CHANGELOG.md`; put `[no changelog]` in the commit message otherwise.
- Commits follow Conventional Commits.

## Before pushing

```sh
dart format --set-exit-if-changed lib test tool
flutter analyze --no-fatal-infos
dart run tool/check_imports.dart
flutter test
```

## Handy environment variables

- `YFMP_NO_STATIC_MIMALLOC=1`: build on Linux hosts where mimalloc's static build fails.
- `YFMP_AUDIO_OUT=null`: send audio to mpv's null output (headless machines, screenshots).

## Docs

Every README and document in yfdm, yfmp, yfme and yfph follows this.

- **No tables.** Not in Markdown, not in HTML, and none faked with aligned text or code blocks. Use a short list with a bold lead word, a sentence, or small sections with headings.
- **README order:** app icon 96 px wide with alt text; `# name`; one bold sentence and one or two plain ones; one line saying it is free and where it runs; screenshots that exist and are current; What it does; Get it; How it works; Privacy; sections only this app needs; Build it; Where things are; The yf series; Licence.
- **Documents:** one `#` title, then a line saying what the document is for. Sentence case headings. Short paragraphs. Relative links that work. The same names for the same things in all four apps.
- **Words:** plain and calm. No hype, no emojis, no em dashes. App names are lowercase (yfdm, yfmp, yfme, yfph), except in identifiers, file names and other literal values.
- **Changelog:** newest version first, `## <version>` headings, bullets.
