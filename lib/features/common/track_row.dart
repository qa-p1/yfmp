import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/colors.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../engine/models.dart';
import 'credits.dart';
import 'menus.dart';
import 'play_intent.dart';

/// The now-playing dot that breathes (spec 02 §1 Groove marker).
class GrooveMarker extends StatefulWidget {
  const GrooveMarker({this.size = 8, this.playing = true, super.key});
  final double size;
  final bool playing;

  @override
  State<GrooveMarker> createState() => _GrooveMarkerState();
}

class _GrooveMarkerState extends State<GrooveMarker> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  void _sync() {
    if (widget.playing && !context.reduceMotion) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GrooveMarker old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Now playing',
    // Own layer: the breathing dot must not repaint the whole list.
    child: RepaintBoundary(
      child: ScaleTransition(
        scale: Tween<double>(begin: 1, end: 0.7).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(color: context.colors.accentText, shape: BoxShape.circle),
        ),
      ),
    ),
  );
}

/// Song row (spec 02 §8 `TrackRow`): art or index, title, explicit badge,
/// subtitle, download state, Groove marker, like + more.
class TrackRow extends ConsumerWidget {
  const TrackRow({
    required this.track,
    required this.onTap,
    this.index,
    this.subtitle,
    this.showArt = true,
    this.dense = false,
    this.onRemoveFromPlaylist,
    this.trailing,
    this.dimmed = false,
    this.card = false,
    super.key,
  });

  final Track track;
  final VoidCallback onTap;
  final int? index;
  final String? subtitle;
  final bool showArt;
  final bool dense;
  final VoidCallback? onRemoveFromPlaylist;
  final Widget? trailing;
  final bool dimmed;

  /// ANM-style bordered card (Home shelves) instead of a plain list row.
  final bool card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final current = ref.watch(currentTrackProvider)?.id == track.id;
    final playing = ref.watch(playbackProvider.select((s) => s.value?.playing ?? false));
    final liked = ref.watch(likedIdsProvider.select((s) => s.value?.contains(track.id) ?? false));
    final dl = ref.watch(downloadMapProvider.select((s) => s.value?[track.id]));
    final online = ref.watch(onlineProvider).value ?? true;
    final unavailable = dimmed || (!online && !track.isLocal && dl?.state != 'done');
    final wide = MediaQuery.sizeOf(context).width >= Layout.expandedMin;
    final art = card ? 52.0 : (dense || wide ? Layout.rowArtDense : Layout.rowArt);

    Widget leading;
    if (showArt) {
      leading = Stack(
        alignment: Alignment.center,
        children: [
          ArtworkImage(url: track.artworkUrl, size: art, radius: 8),
          if (current)
            Container(
              width: art,
              height: art,
              decoration: BoxDecoration(color: c.scrim, borderRadius: BorderRadius.circular(8)),
            ),
          if (current) GrooveMarker(playing: playing),
        ],
      );
    } else {
      leading = SizedBox(
        width: 28,
        child: Center(
          child: current ? GrooveMarker(playing: playing) : Text('${index ?? ''}', style: TypeScale.time.copyWith(color: c.text2)),
        ),
      );
    }

    void menu([Offset? at]) => showTrackMenu(context, ref, track, at: at, onRemoveFromPlaylist: onRemoveFromPlaylist);

    return Opacity(
      opacity: unavailable ? 0.45 : 1,
      child: Semantics(
        button: true,
        label: '${track.title}, ${track.artistLine}${current ? ', now playing' : ''}',
        child: _cardFrame(
          c,
          current,
          PlayIntent(
            track: unavailable ? null : track,
            child: InkWell(
              onTap: unavailable && !track.isLocal ? () => ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text('Needs internet. Download it to play offline.'))) : onTap,
              onLongPress: () {
                HapticFeedback.lightImpact();
                menu();
              },
              onSecondaryTapDown: (d) => menu(d.globalPosition),
              child: Padding(
                padding: card ? const EdgeInsets.fromLTRB(Space.xs, Space.s - 2, 0, Space.s - 2) : EdgeInsets.symmetric(vertical: dense ? Space.xs : Space.s - 2),
                child: Row(
                  children: [
                    leading,
                    const SizedBox(width: Space.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  track.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TypeScale.bodyStrong.copyWith(color: current ? c.accentText : c.text1),
                                ),
                              ),
                              if (track.explicit) ...[const SizedBox(width: Space.xs), const YBadge('E')],
                            ],
                          ),
                          Row(
                            children: [
                              if (dl?.state == 'done') ...[Icon(YIcons.downloaded, size: 14, color: c.success), const SizedBox(width: Space.xs)],
                              if (dl != null && dl.state == 'running')
                                Padding(
                                  padding: const EdgeInsets.only(right: Space.xs),
                                  child: SizedBox.square(
                                    dimension: 12,
                                    child: CircularProgressIndicator(strokeWidth: 2, value: dl.progress == 0 ? null : dl.progress, color: c.accentText),
                                  ),
                                ),
                              if (track.isLocal) ...[Icon(YIcons.localFile, size: 14, color: c.text2), const SizedBox(width: Space.xs)],
                              if (!online && !track.isLocal && dl?.state != 'done') ...[Icon(YIcons.offline, size: 14, color: c.text2), const SizedBox(width: Space.xs)],
                              Expanded(
                                child: subtitle != null
                                    ? Text(
                                        subtitle!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TypeScale.subhead.copyWith(color: c.text2),
                                      )
                                    : CreditLine(
                                        track: track,
                                        hideAlbum: index != null,
                                        style: TypeScale.subhead.copyWith(color: c.text2),
                                        linkColor: c.text1,
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    ?trailing,
                    if (wide && track.durationMs != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Space.m),
                        child: Text(
                          formatClock(Duration(milliseconds: track.durationMs!)),
                          style: TypeScale.time.copyWith(color: c.text2),
                        ),
                      ),
                    if (wide || liked)
                      YIconButton(
                        icon: liked ? YIcons.liked : YIcons.like,
                        label: liked ? 'Unlike' : 'Like',
                        size: 20,
                        color: liked ? c.accentText : c.text2,
                        onPressed: () => ref.read(servicesProvider).library.setLiked(track, !liked),
                      ),
                    Builder(
                      builder: (ctx) => YIconButton(
                        icon: Theme.of(context).platform == TargetPlatform.android ? YIcons.moreVertical : YIcons.more,
                        label: 'More',
                        size: 20,
                        color: c.text2,
                        onPressed: () {
                          final box = ctx.findRenderObject()! as RenderBox;
                          menu(box.localToGlobal(box.size.center(Offset.zero)));
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cardFrame(YColors c, bool current, Widget child) {
    if (!card) return child;
    // The new look has no boxed rows: just a rounded press highlight, and a
    // faint fill on the song that's playing.
    return Material(
      color: current ? c.text1.withValues(alpha: 0.06) : Colors.transparent,
      borderRadius: BorderRadius.circular(Radii.card),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
