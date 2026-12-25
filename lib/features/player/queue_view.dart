import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide RepeatMode;

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tint.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/pressable.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import '../common/credits.dart';
import '../common/m3u.dart';
import '../common/menus.dart';
import '../common/toast.dart';
import '../common/track_row.dart';

/// Queue (spec 03 §9.4): Now playing, Up next, Playing from <context>,
/// Autoplay. Drag to reorder, swipe to remove with Undo, tap to jump.
class QueueView extends ConsumerStatefulWidget {
  const QueueView({required this.tint, super.key});
  final Tint tint;

  @override
  ConsumerState<QueueView> createState() => _QueueViewState();
}

class _QueueViewState extends ConsumerState<QueueView> {
  final _query = TextEditingController();
  bool _finding = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _closeFind() => setState(() {
    _query.clear();
    _finding = false;
  });

  @override
  Widget build(BuildContext context) {
    final tint = widget.tint;
    final st = ref.watch(playbackProvider).value;
    final s = ref.read(servicesProvider);
    ref.watch(settingsTickProvider);
    final q = s.player.queue;
    final t = tint;
    final up = q.upcoming;
    final upNext = up.where((u) => u.section == UpcomingSection.upNext).toList();
    final ctx = up.where((u) => u.section == UpcomingSection.context).toList();
    final auto = up.where((u) => u.section == UpcomingSection.autoplay).toList();
    final autoplayOn = s.settings.get(Settings.autoplay);
    final q2 = _query.text.trim().toLowerCase();
    final matches = q2.isEmpty
        ? const <UpcomingItem>[]
        : [
            for (final u in up)
              if ('${u.track.title} ${u.track.artistLine}'.toLowerCase().contains(q2)) u,
          ];
    final totalMs = up.fold<int>(0, (a, u) => a + (u.track.durationMs ?? 0));

    Widget header(String title, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(Space.l, Space.xl, Space.l, Space.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TypeScale.title2.copyWith(color: t.text1),
            ),
          ),
          ?trailing,
        ],
      ),
    );

    Widget section(List<UpcomingItem> items, UpcomingSection sec) => ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: items.length,
      onReorderStart: (_) => HapticFeedback.lightImpact(),
      proxyDecorator: (child, _, a) => AnimatedBuilder(
        animation: a,
        builder: (_, child) {
          final v = Curves.easeOut.transform(a.value);
          return Transform.scale(
            scale: 1 + 0.03 * v,
            child: Material(
              color: Color.lerp(Colors.transparent, t.surface, v),
              elevation: 12 * v,
              shadowColor: Colors.black54,
              borderRadius: BorderRadius.circular(14),
              child: child,
            ),
          );
        },
        child: child,
      ),
      onReorder: (from, to) {
        HapticFeedback.lightImpact();
        s.player.moveUpcoming(sec, from, to > from ? to - 1 : to);
      },
      itemBuilder: (context, i) {
        final item = items[i];
        return Dismissible(
          key: ValueKey('${sec.name}-${item.indexInSection}-${item.track.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: Space.xl),
            margin: const EdgeInsets.only(left: Space.l, right: Space.s),
            decoration: BoxDecoration(color: context.colors.danger, borderRadius: BorderRadius.circular(12)),
            child: const Icon(YIcons.delete, color: Colors.white),
          ),
          onDismissed: (_) {
            s.player.removeUpcoming(item);
            showToast('Removed from queue', onUndo: () => sec == UpcomingSection.upNext ? s.player.playNext([item.track]) : s.player.addToQueue([item.track]));
          },
          child: Padding(
            padding: const EdgeInsets.only(left: Space.l),
            child: TrackRow(
              track: item.track,
              dense: true,
              inset: false,
              currentColor: t.text1,
              mutedColor: t.text2,
              onTap: () => s.player.skipTo(item),
              trailing: ReorderableDragStartListener(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.all(Space.s),
                  child: Icon(YIcons.dragHandle, color: t.text2, semanticLabel: 'Reorder'),
                ),
              ),
            ),
          ),
        );
      },
    );

    final current = q.current;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.l, Space.xs, Space.s, Space.xs),
          child: Row(
            children: [
              QueuePill(
                icon: YIcons.shuffle,
                label: 'Shuffle',
                on: st?.shuffle ?? false,
                tint: t,
                onTap: () => s.player.setShuffle(!(st?.shuffle ?? false)),
              ),
              const SizedBox(width: Space.s),
              QueuePill(
                icon: st?.repeat == RepeatMode.one ? YIcons.repeatOne : YIcons.repeat,
                label: st?.repeat == RepeatMode.one ? 'Repeat one' : 'Repeat',
                on: !(st?.repeat == RepeatMode.off || st == null),
                tint: t,
                onTap: s.player.cycleRepeat,
              ),
              const Spacer(),
              YIconButton(icon: YIcons.search, label: 'Find in queue', color: _finding ? t.accent : t.text1, onPressed: () => _finding ? _closeFind() : setState(() => _finding = true)),
              Builder(
                builder: (bctx) => YIconButton(
                  icon: YIcons.more,
                  label: 'More',
                  color: t.text1,
                  onPressed: () {
                    final box = bctx.findRenderObject()! as RenderBox;
                    final all = [?current, ...up.map((u) => u.track)];
                    final on = Lasting(context, ref);
                    showActionMenu(
                      context,
                      at: box.localToGlobal(box.size.bottomCenter(Offset.zero)),
                      actions: [
                        MenuAction('Save as playlist', YIcons.addToPlaylist, () => showAddToPlaylist(on.page, on.ref, all)),
                        MenuAction('Saved queues', YIcons.history, () => _savedQueues(on.page, on.ref, all)),
                        MenuAction('Remove duplicates', YIcons.selectAll, () {
                          final n = s.player.removeDuplicates();
                          showToast(n == 0 ? 'No duplicates in the queue' : 'Removed ${plural(n, 'duplicate')}');
                        }),
                        MenuAction('Export as M3U', YIcons.export, () => exportM3u('Queue', all)),
                      ],
                    ).ignore();
                  },
                ),
              ),
            ],
          ),
        ),
        if (up.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.l, 0, Space.l, Space.xs),
            child: Text(
              '${[plural(up.length, 'song'), if (totalMs > 0) formatLength(Duration(milliseconds: totalMs))].join(', ')} coming up',
              style: TypeScale.subhead.copyWith(color: t.text2),
            ),
          ),
        if (_finding)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.xs),
            child: CallbackShortcuts(
              bindings: {const SingleActivator(LogicalKeyboardKey.escape): _closeFind},
              child: TextField(
                controller: _query,
                onChanged: (_) => setState(() {}),
                style: TypeScale.callout.copyWith(color: t.text1),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Find in queue',
                  prefixIcon: Icon(YIcons.search, size: 18, color: t.text2),
                  fillColor: t.text1.withValues(alpha: 0.1),
                ),
              ),
            ),
          ),
        if (q2.isNotEmpty) ...[
          header(matches.isEmpty ? 'No matches' : plural(matches.length, 'match', 'matches')),
          for (final u in matches)
            Padding(
              padding: const EdgeInsets.only(left: Space.l),
              child: TrackRow(track: u.track, dense: true, inset: false, currentColor: t.text1, mutedColor: t.text2, onTap: () => s.player.skipTo(u)),
            ),
        ] else ...[
          if (current != null) ...[
            header('Now playing'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.l),
              child: TrackRow(track: current, inset: false, currentColor: t.text1, mutedColor: t.text2, onTap: () {}),
            ),
          ],
          if (upNext.isNotEmpty) ...[
            header(
              'Up next',
              trailing: QueuePill(
                label: 'Clear',
                tint: t,
                onTap: () {
                  final removed = s.player.clearUpNext();
                  showToast('Up next cleared', onUndo: () => s.player.playNext(removed));
                },
              ),
            ),
            section(upNext, UpcomingSection.upNext),
          ],
          if (ctx.isNotEmpty) ...[header('Playing from ${q.context?.title ?? 'your music'}'), section(ctx, UpcomingSection.context)],
          header(
            'Autoplay',
            trailing: YSwitch(value: autoplayOn, onChanged: (v) => s.settings.set(Settings.autoplay, v)),
          ),
          if (auto.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.l),
              child: Text(autoplayOn ? 'Similar songs play when your queue ends.' : 'Autoplay is off. Playback stops when the queue ends.', style: TypeScale.subhead.copyWith(color: t.text2)),
            )
          else
            Opacity(opacity: 0.6, child: section(auto, UpcomingSection.autoplay)),
        ],
      ],
    );
  }

  Future<void> _savedQueues(BuildContext context, WidgetRef ref, List<Track> tracks) async {
    final s = ref.read(servicesProvider);
    final rows = await (s.db.select(s.db.savedQueues)..where((q) => q.deleted.equals(false))).get();
    if (!context.mounted) return;
    await showActionMenu(
      context,
      header: Text('Saved queues', style: TypeScale.headline.copyWith(color: context.colors.text1)),
      actions: [
        MenuAction('Save this queue', YIcons.add, () async {
          final name = await promptText(context, title: 'Save queue', hint: 'Name');
          if (name == null || name.trim().isEmpty) return;
          await s.library.saveQueue(name.trim(), [for (final t in tracks) t.id]);
          showToast('Queue saved');
        }),
        for (final r in rows)
          MenuAction(r.name, YIcons.queue, () async {
            final ids = (jsonDecode(r.trackIdsJson) as List<Object?>).cast<String>();
            final list = await s.library.tracksByIds(ids);
            await s.player.playContext(QueueContext(type: 'queue', id: r.id, title: r.name), list);
          }),
      ],
    );
  }
}

/// Small art + title header used above lyrics/queue in compact layouts.
class MiniNowPlayingHeader extends ConsumerWidget {
  const MiniNowPlayingHeader({required this.tint, super.key});
  final Tint tint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(currentTrackProvider);
    if (t == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.s),
      child: Row(
        children: [
          ArtworkImage(url: t.artworkUrl, size: 48),
          const SizedBox(width: Space.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.bodyStrong.copyWith(color: tint.text1),
                ),
                CreditLine(
                  track: t,
                  style: TypeScale.subhead.copyWith(color: tint.text2),
                  linkColor: tint.text1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small rounded toggle for the queue's top row: frosted when off, white
/// when on, and it shrinks a touch under the finger.
class QueuePill extends StatelessWidget {
  const QueuePill({required this.label, required this.tint, required this.onTap, this.icon, this.on = false, super.key});
  final IconData? icon;
  final String label;
  final bool on;
  final Tint tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = on ? tint.bottom : tint.text1;
    return Semantics(
      button: true,
      toggled: icon == null ? null : on,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        haptic: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          // 34 tall to look at, 44 tall to hit.
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: Space.m),
              decoration: BoxDecoration(color: on ? tint.text1 : tint.text1.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(Radii.pill)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 16, color: fg), const SizedBox(width: Space.xs + 2)],
                  Text(
                    label,
                    style: TypeScale.callout.weight(650).copyWith(color: fg),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
