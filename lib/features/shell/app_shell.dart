import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/colors.dart';
import '../../core/design/glass.dart';
import '../../core/design/icons.dart';
import '../../core/design/springs.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/playlist_repository.dart';
import '../common/menus.dart';
import '../common/nav.dart';
import '../common/toast.dart';
import '../common/track_row.dart';
import '../player/full_player.dart';
import '../player/mini_player.dart';
import 'shortcuts.dart';

const _labels = ['Home', 'Search', 'Library', 'You'];
const List<IconData> _icons = [YIcons.home, YIcons.search, YIcons.library, YIcons.you];
const List<IconData> _active = [YIcons.homeActive, YIcons.searchActive, YIcons.libraryActive, YIcons.youActive];

/// Remembers the desktop right panel tab (null = closed).
final rightPanelProvider = NotifierProvider<RightPanelNotifier, String?>(RightPanelNotifier.new);

class RightPanelNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void toggle(String tab) => state = state == tab ? null : tab;
  void set(String? tab) => state = tab;
}

final sidebarCollapsedProvider = NotifierProvider<SidebarNotifier, bool>(SidebarNotifier.new);

class SidebarNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
}

/// Compact: tab bar + floating mini player. Medium: rail + mini bar.
/// Expanded: sidebar, content, optional right panel, player bar (spec 03 §2).
class AppShell extends ConsumerWidget {
  const AppShell({required this.shell, super.key});
  final StatefulNavigationShell shell;

  void _go(int i) {
    shell.goBranch(i, initialLocation: i == shell.currentIndex);
    // The keyboard never opens by itself; the search field waits for a tap.
    if (i != 1) appShortcutsFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final w = MediaQuery.sizeOf(context).width;
    final online = ref.watch(onlineProvider).value ?? true;
    final hasTrack = ref.watch(hasTrackProvider);
    final content = Column(
      children: [
        if (!online) const SafeArea(bottom: false, child: OfflineBanner()),
        Expanded(
          child: TabFade(index: shell.currentIndex, child: shell),
        ),
      ],
    );

    Widget body;
    if (w >= Layout.expandedMin) {
      final panel = ref.watch(rightPanelProvider);
      final collapsed = ref.watch(sidebarCollapsedProvider);
      // ANM layout: the sidebar runs full height; the player floats as a
      // card under the content, inset from the edges.
      body = Row(
        children: [
          _Sidebar(index: shell.currentIndex, onSelect: _go, collapsed: collapsed),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: content),
                      if (panel != null)
                        SizedBox(
                          width: Layout.rightPanelWidth,
                          child: RightPanel(tab: panel, onTab: ref.read(rightPanelProvider.notifier).set),
                        ),
                    ],
                  ),
                ),
                if (hasTrack)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, Space.l),
                    child: PlayerBar(panel: panel, onPanel: ref.read(rightPanelProvider.notifier).toggle),
                  ),
              ],
            ),
          ),
        ],
      );
    } else if (w >= Layout.compactMax) {
      body = Row(
        children: [
          NavigationRail(
            backgroundColor: c.surface1,
            selectedIndex: shell.currentIndex,
            onDestinationSelected: _go,
            labelType: NavigationRailLabelType.all,
            destinations: [for (var i = 0; i < 4; i++) NavigationRailDestination(icon: Icon(_icons[i]), selectedIcon: Icon(_active[i]), label: Text(_labels[i]))],
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(child: content),
                if (hasTrack) const MiniPlayer(floating: false),
              ],
            ),
          ),
        ],
      );
    } else {
      // Apple Music style: content runs to the bottom edge and the tab bar
      // and mini player float over it as glass capsules.
      final mq = MediaQuery.of(context);
      final keyboard = mq.viewInsets.bottom > 0;
      final bottom = floatingNavBottom(mq.viewPadding.bottom);
      body = BackdropGroup(
        child: Stack(
          children: [
            Positioned.fill(child: content),
            Positioned(
              left: 0,
              right: 0,
              bottom: bottom + Layout.navHeight + Layout.floatGap,
              child: _FloatIn(shown: hasTrack && !keyboard, child: const MiniPlayer()),
            ),
            Positioned(
              left: Space.m,
              right: Space.m,
              bottom: bottom,
              child: _FloatIn(
                shown: !keyboard,
                child: FloatingTabBar(index: shell.currentIndex, onSelect: _go),
              ),
            ),
          ],
        ),
      );
    }

    return AppShortcuts(
      child: Scaffold(
        backgroundColor: c.bg,
        body: body,
      ),
    );
  }
}

/// Gap under the floating tab bar: just above the home indicator, or a
/// fixed margin on phones without one.
double floatingNavBottom(double safeBottom) => safeBottom > 0 ? safeBottom - 6 : Layout.navBottom - 8;

/// Slides a floating capsule in from below (and back out), like the
/// mockup's mini player arriving with the first song.
class _FloatIn extends StatelessWidget {
  const _FloatIn({required this.shown, required this.child});
  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final d = context.reduceMotion ? Duration.zero : const Duration(milliseconds: 500);
    return IgnorePointer(
      ignoring: !shown,
      child: AnimatedSlide(
        offset: shown ? Offset.zero : const Offset(0, 0.5),
        duration: d,
        curve: YCurves.spring,
        child: AnimatedScale(
          scale: shown ? 1 : 0.92,
          duration: d,
          curve: YCurves.spring,
          child: AnimatedOpacity(
            opacity: shown ? 1 : 0,
            duration: d * 0.6,
            child: shown ? child : ExcludeSemantics(child: child),
          ),
        ),
      ),
    );
  }
}

/// The floating glass tab bar: four tabs over a white pill that slides to
/// the selected tab with a little overshoot.
class FloatingTabBar extends StatelessWidget {
  const FloatingTabBar({required this.index, required this.onSelect, super.key});
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final on = c.isDark ? const Color(0xFFFFFFFF) : c.text1;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: Layout.barMaxTextScale,
      child: Glass(
        radius: Layout.navHeight / 2,
        child: SizedBox(
          height: Layout.navHeight,
          child: LayoutBuilder(
            builder: (context, box) {
              final cell = (box.maxWidth - 12) / 4;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 550),
                    curve: YCurves.spring,
                    top: 6,
                    bottom: 6,
                    left: 6 + cell * index,
                    width: cell,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: on.withValues(alpha: c.isDark ? 0.13 : 0.08),
                        borderRadius: BorderRadius.circular(27),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      children: [
                        for (var i = 0; i < 4; i++)
                          Expanded(
                            child: Semantics(
                              button: true,
                              selected: i == index,
                              label: _labels[i],
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  if (i != index) unawaited(HapticFeedback.selectionClick());
                                  onSelect(i);
                                },
                                child: ExcludeSemantics(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(i == index ? _active[i] : _icons[i], size: 22, color: i == index ? on : on.withValues(alpha: 0.62)),
                                      const SizedBox(height: 2),
                                      Text(
                                        _labels[i],
                                        maxLines: 1,
                                        style: TypeScale.micro.copyWith(fontWeight: FontWeight.w700, color: i == index ? on : on.withValues(alpha: 0.62)),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Puts the toast pill over the whole app, clear of the floating tab bar,
/// the mini player (when a song is loaded) and the keyboard.
class ToastHost extends ConsumerWidget {
  const ToastHost({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    final hasTrack = ref.watch(hasTrackProvider);
    final double bottom;
    if (mq.viewInsets.bottom > 0) {
      bottom = mq.viewInsets.bottom + Space.l;
    } else if (w < Layout.compactMax) {
      bottom = floatingNavBottom(mq.viewPadding.bottom) + Layout.navHeight + Layout.floatGap + (hasTrack ? Layout.miniPlayerHeight + Layout.floatGap : 0) + Space.s;
    } else if (w < Layout.expandedMin) {
      bottom = mq.viewPadding.bottom + Space.l + (hasTrack ? Layout.miniPlayerHeight + Space.s : 0);
    } else {
      bottom = (hasTrack ? Layout.playerBarHeight : 0) + Space.x3;
    }
    return Stack(
      children: [
        child,
        ToastLayer(bottom: bottom),
      ],
    );
  }
}

/// True while something is loaded here or on a targeted device.
final hasTrackProvider = Provider<bool>((ref) => ref.watch(targetDeviceProvider).value != null || ref.watch(currentTrackProvider) != null);

class _Sidebar extends ConsumerStatefulWidget {
  const _Sidebar({required this.index, required this.onSelect, required this.collapsed});
  final int index;
  final ValueChanged<int> onSelect;
  final bool collapsed;

  @override
  ConsumerState<_Sidebar> createState() => _SidebarState();
}

/// Desktop sidebar (ANM parity): tabs, Downloads, a filterable playlist
/// list with pins and a now-playing marker, and quick find/shortcut help.
class _SidebarState extends ConsumerState<_Sidebar> {
  final _filter = TextEditingController();
  bool _filtering = false;

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  void _closeFilter() => setState(() {
    _filter.clear();
    _filtering = false;
  });

  Future<void> _create() async {
    final s = ref.read(servicesProvider);
    final name = await promptText(context, title: 'New playlist', hint: 'Name', confirm: 'Create');
    if (name == null || name.trim().isEmpty || !mounted) return;
    final id = await s.playlists.create(name.trim());
    if (!mounted) return;
    widget.onSelect(2);
    context.openPlaylist(id);
  }

  Widget _navRow(YColors c, {required IconData icon, required String label, required bool selected, required VoidCallback onTap, Widget? badge}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.s, vertical: 1),
    child: Material(
      color: selected ? c.surface3 : Colors.transparent,
      borderRadius: BorderRadius.circular(Radii.control),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Tooltip(
          message: widget.collapsed ? label : '',
          child: SizedBox(
            height: 40,
            child: Row(
              children: [
                // ANM: a short accent bar marks the current page.
                Container(
                  width: 3,
                  height: 18,
                  decoration: BoxDecoration(color: selected ? c.accentText : Colors.transparent, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(width: Space.m - 3),
                Icon(icon, color: selected ? c.text1 : c.text2, size: 20),
                if (!widget.collapsed) ...[
                  const SizedBox(width: Space.m),
                  Expanded(
                    child: Text(
                      label,
                      style: TypeScale.callout.copyWith(fontSize: 15, color: selected ? c.text1 : c.text2, fontWeight: selected ? FontWeight.w600 : FontWeight.w500),
                    ),
                  ),
                  if (badge != null)
                    Padding(
                      padding: const EdgeInsets.only(right: Space.m),
                      child: badge,
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    final collapsed = widget.collapsed;
    final playlists = ref.watch(playlistsProvider).value;
    final update = ref.watch(updateProvider).value;
    final downloads = ref.watch(downloadsProvider).value ?? const [];
    final active = downloads.where((d) => d.state == 'queued' || d.state == 'running').length;
    final playing = ref.watch(playbackProvider.select((v) => v.value?.playing ?? false));
    ref.watch(currentTrackProvider);
    final qctx = s.player.queue.context;
    final playingId = qctx?.type == 'playlist' ? qctx!.id : null;
    final path = context.currentPath;
    final term = _filter.text.trim().toLowerCase();
    final all = playlists ?? const <PlaylistSummary>[];
    final visible = all.where((p) => p.row.name.toLowerCase().contains(term)).toList()
      ..sort((a, b) {
        final pa = a.row.pinnedAt != null ? 0 : 1;
        final pb = b.row.pinnedAt != null ? 0 : 1;
        return pa != pb ? pa - pb : a.row.name.toLowerCase().compareTo(b.row.name.toLowerCase());
      });

    Widget badge(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(Radii.pill)),
      child: Text(
        text,
        style: TypeScale.micro.copyWith(color: c.onAccent, fontWeight: FontWeight.w700),
      ),
    );

    return Container(
      width: collapsed ? 72.0 : Layout.sidebarWidth,
      decoration: BoxDecoration(
        color: c.surface1,
        border: Border(right: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.s, Space.m),
              child: Row(
                children: [
                  if (!collapsed) ...[
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(10)),
                      child: Icon(YIcons.waveform, size: 20, color: c.onAccent),
                    ),
                    const SizedBox(width: Space.m - 2),
                    Expanded(
                      child: Text(
                        'YFMP',
                        style: TypeScale.headline.copyWith(fontSize: 18, color: c.text1, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                      ),
                    ),
                    YIconButton(icon: YIcons.search, label: 'Quick find (Ctrl K)', size: 20, color: c.text2, onPressed: () => showCommandPalette(context)),
                  ],
                  YIconButton(icon: YIcons.listView, label: collapsed ? 'Expand sidebar' : 'Collapse sidebar', size: 20, color: c.text2, onPressed: ref.read(sidebarCollapsedProvider.notifier).toggle),
                ],
              ),
            ),
            for (var i = 0; i < 4; i++)
              _navRow(
                c,
                icon: i == widget.index && !path.startsWith('/you/downloads') ? _active[i] : _icons[i],
                label: _labels[i],
                selected: i == widget.index && !path.startsWith('/you/downloads'),
                onTap: () => widget.onSelect(i),
                badge: i == 3 && update != null
                    ? Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: c.accentText, shape: BoxShape.circle),
                      )
                    : null,
              ),
            _navRow(
              c,
              icon: YIcons.download,
              label: 'Downloads',
              selected: path.startsWith('/you/downloads'),
              onTap: () => context.goPath('/you/downloads'),
              badge: active > 0 ? badge('$active') : null,
            ),
            if (!collapsed) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.xs, Space.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => context.goTab(2),
                        child: Text(
                          'PLAYLISTS',
                          style: TypeScale.micro.copyWith(color: c.text2, fontWeight: FontWeight.w700, letterSpacing: 0.8),
                        ),
                      ),
                    ),
                    if (all.isNotEmpty)
                      YIconButton(
                        icon: _filtering ? YIcons.close : YIcons.filter,
                        label: _filtering ? 'Close playlist filter' : 'Filter playlists',
                        size: 16,
                        color: c.text2,
                        onPressed: () => _filtering ? _closeFilter() : setState(() => _filtering = true),
                      ),
                    YIconButton(icon: YIcons.add, label: 'New playlist', size: 18, color: c.text2, onPressed: _create),
                  ],
                ),
              ),
              if (_filtering)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.s, 0, Space.s, Space.xs),
                  child: CallbackShortcuts(
                    bindings: {const SingleActivator(LogicalKeyboardKey.escape): _closeFilter},
                    child: TextField(
                      controller: _filter,
                      onChanged: (_) => setState(() {}),
                      style: TypeScale.callout.copyWith(color: c.text1),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Find a playlist…',
                        filled: true,
                        fillColor: c.surface2,
                        contentPadding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.control), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: playlists == null
                    ? const SizedBox.shrink()
                    : all.isEmpty
                    ? Align(
                        alignment: Alignment.topLeft,
                        child: TextButton.icon(
                          onPressed: _create,
                          icon: Icon(YIcons.add, size: 16, color: c.text2),
                          label: Text('Create your first playlist', style: TypeScale.callout.copyWith(color: c.text2)),
                        ),
                      )
                    : visible.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(Space.l),
                        child: Text('No playlists match.', style: TypeScale.callout.copyWith(color: c.text2)),
                      )
                    : ListView(
                        padding: const EdgeInsets.symmetric(horizontal: Space.s),
                        children: [
                          for (final p in visible)
                            _SidebarPlaylist(
                              summary: p,
                              selected: path.endsWith('/playlist/${Uri.encodeComponent(p.row.id)}'),
                              isSource: playingId == p.row.id,
                              playing: playing,
                              onOpen: () {
                                widget.onSelect(2);
                                context.openPlaylist(p.row.id);
                              },
                              onPin: () => s.playlists.setPinned(p.row.id, p.row.pinnedAt == null),
                            ),
                        ],
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.s, Space.xs, Space.s, Space.s),
                child: Row(
                  children: [
                    YIconButton(icon: YIcons.settings, label: 'Settings', size: 20, color: c.text2, onPressed: () => context.openSettings()),
                    YIconButton(icon: YIcons.keyboard, label: 'Keyboard shortcuts (?)', size: 20, color: c.text2, onPressed: () => showShortcutHelp(context)),
                  ],
                ),
              ),
            ] else
              const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _SidebarPlaylist extends StatefulWidget {
  const _SidebarPlaylist({required this.summary, required this.selected, required this.isSource, required this.playing, required this.onOpen, required this.onPin});
  final PlaylistSummary summary;
  final bool selected;
  final bool isSource;
  final bool playing;
  final VoidCallback onOpen;
  final VoidCallback onPin;

  @override
  State<_SidebarPlaylist> createState() => _SidebarPlaylistState();
}

class _SidebarPlaylistState extends State<_SidebarPlaylist> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = widget.summary;
    final pinned = p.row.pinnedAt != null;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Material(
        color: widget.selected ? c.surface3 : Colors.transparent,
        borderRadius: BorderRadius.circular(Radii.control),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.control),
          onTap: widget.onOpen,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                CoverCollage(urls: p.covers, size: 36, radius: Radii.artSmall),
                const SizedBox(width: Space.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.row.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TypeScale.callout.copyWith(color: widget.isSource ? c.accentText : c.text1, fontWeight: FontWeight.w600),
                      ),
                      if (widget.isSource)
                        Row(
                          children: [
                            GrooveMarker(size: 10, playing: widget.playing),
                            const SizedBox(width: Space.xs),
                            Text(
                              widget.playing ? 'Playing' : 'Paused',
                              style: TypeScale.micro.copyWith(color: c.accentText, fontWeight: FontWeight.w600),
                            ),
                          ],
                        )
                      else
                        Text(plural(p.count, 'song'), style: TypeScale.micro.copyWith(color: c.text2)),
                    ],
                  ),
                ),
                if (_hover || pinned)
                  YIconButton(
                    icon: pinned ? YIcons.pinned : YIcons.pin,
                    label: pinned ? 'Unpin ${p.row.name}' : 'Pin ${p.row.name}',
                    size: 14,
                    color: pinned ? c.accentText : c.text2,
                    onPressed: widget.onPin,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Switching tabs: the new tab rises 16 px and fades in.
class TabFade extends StatefulWidget {
  const TabFade({required this.index, required this.child, super.key});
  final int index;
  final Widget child;

  @override
  State<TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<TabFade> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, value: 1, duration: const Duration(milliseconds: 340));

  @override
  void didUpdateWidget(TabFade old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !context.reduceMotion) _in.forward(from: 0);
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _in,
    builder: (_, child) {
      // Same tree every frame, so the tabs underneath keep their state.
      final v = YCurves.glide.transform(_in.value);
      return Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child),
      );
    },
    child: widget.child,
  );
}
