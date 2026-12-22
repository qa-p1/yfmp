import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../common/menus.dart';
import '../common/nav.dart';
import '../common/sheets.dart';
import '../common/toast.dart';
import '../player/controls.dart';
import '../player/devices_sheet.dart';
import '../search/search_page.dart' show searchFocusRequests;
import '../settings/settings_screen.dart' show SettingsSection;
import 'app_shell.dart';

class _Intent extends Intent {
  const _Intent(this.run, {this.whileTyping = false});
  final void Function() run;
  final bool whileTyping;
}

/// Disabled (so the key is NOT consumed and reaches the text field) while
/// typing, unless the shortcut is a modifier combo meant to work anyway.
class _RunAction extends Action<_Intent> {
  @override
  bool isEnabled(_Intent intent) => intent.whileTyping || !_typing();

  @override
  Object? invoke(_Intent intent) {
    intent.run();
    return null;
  }
}

/// True while a text field has focus. The focus node belongs to a Focus
/// widget inside EditableText, so look up the tree rather than at it.
bool _typing() {
  final ctx = FocusManager.instance.primaryFocus?.context;
  if (ctx == null) return false;
  return ctx.widget is EditableText || ctx.findAncestorWidgetOfExactType<EditableText>() != null;
}

/// Focus home for app-wide shortcuts; tab switches return focus here so
/// a hidden text field can't swallow keys.
final appShortcutsFocus = FocusNode(debugLabel: 'app shortcuts');

/// Desktop keyboard map (spec 03 §12). Single-key shortcuts are ignored
/// while a text field has focus.
class AppShortcuts extends ConsumerWidget {
  const AppShortcuts({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.read(servicesProvider);
    final controls = PlayerControls(ref);
    final ctrl = Theme.of(context).platform == TargetPlatform.macOS;
    SingleActivator mod(LogicalKeyboardKey k, {bool shift = false}) => SingleActivator(k, control: !ctrl, meta: ctrl, shift: shift);
    void speedBy(double d) {
      final v = (((s.player.state.speed + d) * 4).round() / 4).clamp(0.5, 2.0);
      unawaited(s.player.setSpeed(v));
      showToast('Speed ${v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '')}×');
    }

    final actions = <String, void Function()>{
      'play': controls.toggle,
      'seekBack': () => controls.seekBy(-1),
      'seekFwd': () => controls.seekBy(1),
      'seekBack30': () => s.player.seekBy(-30),
      'seekFwd30': () => s.player.seekBy(30),
      'prev': controls.previous,
      'next': controls.next,
      'volUp': () => controls.setVolume((s.player.state.volume + 5).clamp(0, 100)),
      'volDown': () => controls.setVolume((s.player.state.volume - 5).clamp(0, 100)),
      'mute': () => controls.setVolume(s.player.state.volume == 0 ? 80 : 0),
      'like': () {
        final t = s.player.state.track;
        if (t != null) unawaited(s.library.setLiked(t, true));
      },
      'shuffle': () => controls.shuffle(!s.player.state.shuffle),
      'repeat': controls.cycleRepeat,
      'autoplay': () {
        final on = !s.settings.get(Settings.autoplay);
        unawaited(s.settings.set(Settings.autoplay, on));
        showToast(on ? 'Autoplay on' : 'Autoplay off');
      },
      'slower': () => speedBy(-0.25),
      'faster': () => speedBy(0.25),
      'speedReset': () {
        unawaited(s.player.setSpeed(1));
        showToast('Speed 1×');
      },
      'sleep': () {
        if (s.player.state.track == null) return;
        final on = s.player.state.sleepAt != null || s.player.state.sleepAtEndOfTrack;
        s.player.setSleepTimer(on ? null : const Duration(minutes: 30));
        showToast(on ? 'Sleep timer off' : 'Stopping in 30 minutes');
      },
      'queue': () => ref.read(rightPanelProvider.notifier).toggle('queue'),
      'lyrics': () => ref.read(rightPanelProvider.notifier).toggle('lyrics'),
      'devices': () => showDevicesSheet(context),
      'player': context.openPlayer,
      'palette': () => showCommandPalette(context),
      'search': () {
        context.goTab(1);
        WidgetsBinding.instance.addPostFrameCallback((_) => searchFocusRequests.value++);
      },
      'settings': () => context.openSettings(),
      'newPlaylist': () async {
        final name = await promptText(context, title: 'New playlist', hint: 'Name', confirm: 'Create');
        if (name != null && name.trim().isNotEmpty) {
          final id = await s.playlists.create(name.trim());
          if (context.mounted) context.openPlaylist(id);
        }
      },
      'help': () => showShortcutHelp(context),
      'close': () => ref.read(rightPanelProvider.notifier).set(null),
      // Pages open inside each tab's own navigator, which this context sits
      // above; the router knows the whole stack.
      'back': () {
        final r = GoRouter.of(context);
        if (r.canPop()) r.pop();
      },
    };
    final map = <ShortcutActivator, _Intent>{};
    for (final sc in appShortcuts) {
      final run = actions[sc.id]!;
      for (final a in sc.activators(mod)) {
        map[a] = _Intent(run, whileTyping: sc.whileTyping);
      }
    }
    return Shortcuts(
      shortcuts: map,
      child: Actions(
        actions: {_Intent: _RunAction()},
        child: Focus(focusNode: appShortcutsFocus, autofocus: true, child: child),
      ),
    );
  }
}

typedef _Mod = SingleActivator Function(LogicalKeyboardKey k, {bool shift});

/// One keyboard shortcut. The same table drives the bindings and the
/// help sheet, so the two can't drift apart (ANM parity).
class AppShortcut {
  const AppShortcut(this.id, this.keys, this.label, this.activators, {this.group = 'Playback', this.whileTyping = false});
  final String id;
  final String keys;
  final String label;
  final String group;
  final List<ShortcutActivator> Function(_Mod mod) activators;

  /// Modifier shortcuts still work while a text field has focus.
  final bool whileTyping;
}

List<ShortcutActivator> _k(LogicalKeyboardKey k, {bool shift = false, bool alt = false}) => [SingleActivator(k, shift: shift, alt: alt)];

final appShortcuts = <AppShortcut>[
  AppShortcut('play', 'Space', 'Play or pause', (_) => _k(LogicalKeyboardKey.space)),
  AppShortcut('seekBack', '←', 'Seek back', (_) => _k(LogicalKeyboardKey.arrowLeft)),
  AppShortcut('seekFwd', '→', 'Seek forward', (_) => _k(LogicalKeyboardKey.arrowRight)),
  AppShortcut('seekBack30', 'Shift ←', 'Back 30 seconds', (_) => _k(LogicalKeyboardKey.arrowLeft, shift: true)),
  AppShortcut('seekFwd30', 'Shift →', 'Forward 30 seconds', (_) => _k(LogicalKeyboardKey.arrowRight, shift: true)),
  AppShortcut('prev', 'Ctrl ←', 'Previous song', (m) => [m(LogicalKeyboardKey.arrowLeft)], whileTyping: true),
  AppShortcut('next', 'Ctrl →', 'Next song', (m) => [m(LogicalKeyboardKey.arrowRight)], whileTyping: true),
  AppShortcut('volUp', '↑', 'Volume up', (_) => _k(LogicalKeyboardKey.arrowUp)),
  AppShortcut('volDown', '↓', 'Volume down', (_) => _k(LogicalKeyboardKey.arrowDown)),
  AppShortcut('mute', 'M', 'Mute or unmute', (_) => _k(LogicalKeyboardKey.keyM)),
  AppShortcut('like', 'L', 'Like the current song', (_) => _k(LogicalKeyboardKey.keyL)),
  AppShortcut('shuffle', 'S', 'Shuffle', (_) => _k(LogicalKeyboardKey.keyS), group: 'Modes'),
  AppShortcut('repeat', 'R', 'Cycle repeat', (_) => _k(LogicalKeyboardKey.keyR), group: 'Modes'),
  AppShortcut('autoplay', 'A', 'Autoplay on or off', (_) => _k(LogicalKeyboardKey.keyA), group: 'Modes'),
  AppShortcut('slower', '[', 'Slower', (_) => _k(LogicalKeyboardKey.bracketLeft), group: 'Modes'),
  AppShortcut('faster', ']', 'Faster', (_) => _k(LogicalKeyboardKey.bracketRight), group: 'Modes'),
  AppShortcut('speedReset', '0', 'Normal speed', (_) => _k(LogicalKeyboardKey.digit0), group: 'Modes'),
  AppShortcut('sleep', 'T', '30-minute sleep timer on or off', (_) => _k(LogicalKeyboardKey.keyT), group: 'Modes'),
  AppShortcut('queue', 'Q', 'Queue', (_) => _k(LogicalKeyboardKey.keyQ), group: 'Views'),
  AppShortcut('lyrics', 'Y', 'Lyrics', (_) => _k(LogicalKeyboardKey.keyY), group: 'Views'),
  AppShortcut('devices', 'D', 'Devices', (_) => _k(LogicalKeyboardKey.keyD), group: 'Views'),
  AppShortcut('player', 'F or F11', 'Full-screen player', (_) => [const SingleActivator(LogicalKeyboardKey.keyF), const SingleActivator(LogicalKeyboardKey.f11)], group: 'Views'),
  AppShortcut('palette', 'Ctrl K', 'Quick find', (m) => [m(LogicalKeyboardKey.keyK)], group: 'App', whileTyping: true),
  AppShortcut('search', 'Ctrl F or /', 'Search', (m) => [m(LogicalKeyboardKey.keyF), const SingleActivator(LogicalKeyboardKey.slash)], group: 'App'),
  AppShortcut('settings', 'Ctrl ,', 'Settings', (m) => [m(LogicalKeyboardKey.comma)], group: 'App', whileTyping: true),
  AppShortcut('newPlaylist', 'Ctrl N', 'New playlist', (m) => [m(LogicalKeyboardKey.keyN)], group: 'App', whileTyping: true),
  AppShortcut('help', '?', 'This list', (_) => [const CharacterActivator('?')], group: 'App'),
  AppShortcut('back', 'Alt ←', 'Back', (_) => _k(LogicalKeyboardKey.arrowLeft, alt: true), group: 'App', whileTyping: true),
  AppShortcut('close', 'Esc', 'Close the side panel', (_) => _k(LogicalKeyboardKey.escape), group: 'App'),
];

void showShortcutHelp(BuildContext context) {
  final mac = Theme.of(context).platform == TargetPlatform.macOS;
  final groups = <String, List<AppShortcut>>{};
  for (final sc in appShortcuts) {
    (groups[sc.group] ??= []).add(sc);
  }
  unawaited(
    showYDialog<void>(
      context,
      builder: (ctx) {
        final c = ctx.colors;
        return YDialog(
          title: 'Keyboard shortcuts',
          content: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.6),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (gi, g) in groups.entries.indexed) ...[
                    Padding(
                      padding: EdgeInsets.only(top: gi == 0 ? 0 : Space.l, bottom: Space.xs),
                      child: Text(
                        g.key,
                        style: TypeScale.footnote.copyWith(color: c.text2, fontWeight: FontWeight.w700),
                      ),
                    ),
                    for (final sc in g.value)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: Space.xs),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 130,
                              child: Text(
                                mac ? sc.keys.replaceAll('Ctrl', '⌘') : sc.keys,
                                style: TypeScale.callout.copyWith(color: c.text1, fontWeight: FontWeight.w700),
                              ),
                            ),
                            Expanded(
                              child: Text(sc.label, style: TypeScale.callout.copyWith(color: c.text2)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
          actions: [YButton(label: 'Done', onPressed: () => Navigator.pop(ctx))],
        );
      },
    ),
  );
}

/// Ranking ported from ANM quick-find: exact prefix > word prefix > fuzzy.
int quickFindScore(String query, String text) {
  final q = query.toLowerCase().trim();
  final t = text.toLowerCase();
  if (q.isEmpty) return 0;
  if (t == q) return 1000;
  if (t.startsWith(q)) return 800 - t.length;
  if (t.split(RegExp(r'[\s\-_·]+')).any((w) => w.startsWith(q))) return 600 - t.length;
  if (t.contains(q)) return 400 - t.indexOf(q);
  var i = 0;
  var gaps = 0;
  for (final ch in t.split('')) {
    if (i < q.length && ch == q[i]) {
      i++;
    } else if (i > 0) {
      gaps++;
    }
  }
  return i == q.length ? 200 - gaps : -1;
}

class _Cmd {
  const _Cmd(this.label, this.icon, this.run, {this.subtitle, this.art, this.track, this.boost = 0});
  final String label;
  final String? subtitle;
  final IconData icon;
  final String? art;
  final Track? track;
  final int boost;
  final FutureOr<void> Function() run;
}

Future<void> showCommandPalette(BuildContext context) => showYDialog<void>(context, builder: (_) => const _CommandPalette());

class _CommandPalette extends ConsumerStatefulWidget {
  const _CommandPalette();

  @override
  ConsumerState<_CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends ConsumerState<_CommandPalette> {
  final _q = TextEditingController();
  int _sel = 0;
  List<_Cmd> _online = const [];
  Timer? _debounce;
  int _gen = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  List<_Cmd> _commands() {
    final s = ref.read(servicesProvider);
    final p = s.player;
    final nav = context;
    return [
      _Cmd('Play/pause', YIcons.play, p.toggle),
      _Cmd('Next', YIcons.next, p.next),
      _Cmd('Previous', YIcons.previous, p.previous),
      _Cmd(p.state.shuffle ? 'Shuffle off' : 'Shuffle on', YIcons.shuffle, () => p.setShuffle(!p.state.shuffle)),
      _Cmd('Repeat: ${p.state.repeat.next.name}', YIcons.repeat, p.cycleRepeat),
      for (final m in const [15, 30, 60]) _Cmd('Sleep in $m minutes', YIcons.sleep, () => p.setSleepTimer(Duration(minutes: m))),
      _Cmd('Go to Home', YIcons.home, () => nav.goTab(0)),
      _Cmd('Go to Search', YIcons.search, () => nav.goTab(1)),
      _Cmd('Go to Library', YIcons.library, () => nav.goTab(2)),
      _Cmd('Go to Downloads', YIcons.download, () => nav.goPath('/you/downloads')),
      _Cmd('Go to Insights', YIcons.insights, () => nav.goPath('/you/insights')),
      for (final sec in SettingsSection.values.where((s) => s.visible)) _Cmd('Open settings: ${sec.title}', YIcons.settings, () => nav.openSettings(sec.name)),
      _Cmd('Open About and updates', YIcons.info, () => nav.goPath('/you/about')),
      _Cmd('Toggle theme', YIcons.settings, () {
        final cur = s.settings.get(Settings.themeMode);
        s.settings.set(Settings.themeMode, cur == 'dark' ? 'light' : 'dark');
      }),
      _Cmd('Keyboard shortcuts', YIcons.command, () => showShortcutHelp(nav)),
    ];
  }

  void _search(String q) {
    _debounce?.cancel();
    if (q.trim().length < 2) {
      setState(() => _online = const []);
      return;
    }
    final gen = ++_gen;
    _debounce = Timer(const Duration(milliseconds: 250), () async {
      final s = ref.read(servicesProvider);
      try {
        final r = await s.yt.search(q);
        if (!mounted || gen != _gen) return;
        setState(() {
          _online = [
            for (final t in r.songs.take(5)) _Cmd(t.title, YIcons.note, () => s.player.startRadio(t), subtitle: 'Song · ${t.artistLine}', art: t.artworkUrl, track: t),
            for (final a in r.albums.take(3)) _Cmd(a.title, YIcons.notes, () => context.openAlbum(a.id), subtitle: '${a.kind.label} · ${a.artistLine}', art: a.artworkUrl),
            for (final a in r.artists.take(3)) _Cmd(a.name, YIcons.artist, () => context.openArtist(a.id), subtitle: 'Artist', art: a.thumbnailUrl),
          ];
        });
      } on Object {
        // Offline: library and commands still work.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    final q = _q.text;
    final lib = ref.watch(librarySearchProvider(q)).value ?? const <Track>[];
    final playlists = ref.watch(playlistsProvider).value ?? const [];
    final local = <_Cmd>[
      for (final t in lib.take(8))
        _Cmd(
          t.title,
          YIcons.note,
          () => s.player.playTrack(
            t,
            context: const QueueContext(type: 'search', id: 'palette', title: 'Search'),
          ),
          subtitle: 'In your library · ${t.artistLine}',
          art: t.artworkUrl,
          track: t,
          boost: 150,
        ),
      for (final p in playlists) _Cmd(p.row.name, YIcons.notes, () => context.openPlaylist(p.row.id), subtitle: 'Playlist', art: p.covers.firstOrNull, boost: 100),
      ..._commands(),
    ];
    final ranked = q.isEmpty
        ? _commands()
        : ([
            for (final cmd in local)
              if (quickFindScore(q, cmd.label) >= 0) (quickFindScore(q, cmd.label) + cmd.boost, cmd),
          ]..sort((a, b) => b.$1.compareTo(a.$1))).map((e) => e.$2).toList();
    final items = [...ranked.take(12), ..._online];
    final sel = _sel.clamp(0, items.isEmpty ? 0 : items.length - 1);

    Future<void> run(_Cmd cmd, {bool queue = false}) async {
      Navigator.pop(context);
      if (queue && cmd.track != null) {
        s.player.addToQueue([cmd.track!]);
        showToast('Added to queue');
      } else {
        await cmd.run();
      }
    }

    return Align(
      alignment: const Alignment(0, -0.6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.l),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640, maxHeight: 520),
          child: Material(
            color: c.surface1,
            borderRadius: BorderRadius.circular(Radii.modal),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.arrowDown): () => setState(() => _sel = (sel + 1).clamp(0, items.isEmpty ? 0 : items.length - 1)),
                    const SingleActivator(LogicalKeyboardKey.arrowUp): () => setState(() => _sel = (sel - 1).clamp(0, 999)),
                    const SingleActivator(LogicalKeyboardKey.enter): () {
                      if (items.isNotEmpty) unawaited(run(items[sel]));
                    },
                    const SingleActivator(LogicalKeyboardKey.enter, shift: true): () {
                      if (items.isNotEmpty) unawaited(run(items[sel], queue: true));
                    },
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(Space.xl, Space.s, Space.l, Space.s),
                    child: Row(
                      children: [
                        Icon(YIcons.search, size: 22, color: c.text2),
                        const SizedBox(width: Space.m),
                        Expanded(
                          child: TextField(
                            controller: _q,
                            autofocus: true,
                            style: TypeScale.headline.copyWith(color: c.text1),
                            cursorColor: c.accentText,
                            decoration: InputDecoration(
                              hintText: 'Songs, playlists or commands',
                              hintStyle: TypeScale.headline.copyWith(color: c.text3, fontWeight: FontWeight.w400),
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: Space.l),
                            ),
                            onChanged: (v) {
                              setState(() => _sel = 0);
                              _search(v);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(height: 1, thickness: 1, color: c.line),
                Flexible(
                  child: items.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(Space.xxl),
                          child: Text('Nothing for “${_q.text}”', style: TypeScale.body.copyWith(color: c.text2)),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(Space.s),
                          itemCount: items.length,
                          itemBuilder: (_, i) => _PaletteRow(cmd: items[i], selected: i == sel, onTap: () => run(items[i]), onHover: () => setState(() => _sel = i)),
                        ),
                ),
                Divider(height: 1, thickness: 1, color: c.line),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: Space.s + 2),
                  child: Row(
                    children: [
                      _KeyHint(keys: '↵', label: 'Open'),
                      const SizedBox(width: Space.l),
                      _KeyHint(keys: '⇧ ↵', label: 'Add to queue'),
                      const Spacer(),
                      _KeyHint(keys: 'Esc', label: 'Close'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaletteRow extends StatelessWidget {
  const _PaletteRow({required this.cmd, required this.selected, required this.onTap, required this.onHover});
  final _Cmd cmd;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onHover;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MouseRegion(
      onEnter: (_) => onHover(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s),
          decoration: BoxDecoration(color: selected ? c.text1.withValues(alpha: 0.08) : Colors.transparent, borderRadius: BorderRadius.circular(Radii.control)),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 36,
                child: cmd.art != null
                    ? ArtworkImage(url: cmd.art, size: 36)
                    : DecoratedBox(
                        decoration: BoxDecoration(color: c.text1.withValues(alpha: 0.07), borderRadius: BorderRadius.circular(Radii.artSmall)),
                        child: Icon(cmd.icon, size: 18, color: c.text1),
                      ),
              ),
              const SizedBox(width: Space.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      cmd.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.bodyStrong.copyWith(color: c.text1),
                    ),
                    if (cmd.subtitle != null)
                      Text(
                        cmd.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TypeScale.subhead.copyWith(color: c.text2),
                      ),
                  ],
                ),
              ),
              AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: const Duration(milliseconds: 140),
                child: Icon(YIcons.chevronRight, size: 16, color: c.text3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeyHint extends StatelessWidget {
  const _KeyHint({required this.keys, required this.label});
  final String keys;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: c.text1.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(5)),
          child: Text(
            keys,
            style: TypeScale.micro.copyWith(color: c.text2, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: Space.xs + 2),
        Text(label, style: TypeScale.footnote.copyWith(color: c.text3)),
      ],
    );
  }
}
