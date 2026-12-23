import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tint.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/models.dart';
import 'art_glow.dart';
import 'menus.dart';

double tileSize(BuildContext context) => MediaQuery.sizeOf(context).width >= Layout.expandedMin ? Layout.tileExpanded : Layout.tileCompact;

/// Square art + title + subtitle; artists are circular (spec 02 §8).
class MediaTile extends ConsumerWidget {
  const MediaTile({required this.item, required this.onTap, this.size, this.artOverride, super.key});
  final MediaItem item;
  final VoidCallback onTap;
  final double? size;
  final Widget? artOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = size ?? tileSize(context);
    final circle = item is ArtistItem;
    return SizedBox(
      width: s,
      child: Semantics(
        button: true,
        label: '${item.title}${item.subtitle == null ? '' : ', ${item.subtitle}'}',
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.artLarge),
          onTap: onTap,
          onLongPress: () {
            HapticFeedback.lightImpact();
            showItemMenu(context, ref, item);
          },
          onSecondaryTapDown: (d) => showItemMenu(context, ref, item, at: d.globalPosition),
          child: Column(
            crossAxisAlignment: circle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              artOverride ?? ArtworkImage(url: item.artworkUrl, size: s, radius: Radii.artLarge, circle: circle),
              const SizedBox(height: Space.s),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: circle ? TextAlign.center : TextAlign.start,
                style: TypeScale.bodyStrong.copyWith(color: c.text1),
              ),
              if (item.subtitle != null)
                Text(
                  item.subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: circle ? TextAlign.center : TextAlign.start,
                  style: TypeScale.subhead.copyWith(color: c.text2),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Height of a shelf of [MediaTile]s.
double shelfHeight(BuildContext context) => tileSize(context) + Space.s + 22 + 18 + 4;

/// Shelf of media tiles.
class MediaShelf extends StatelessWidget {
  const MediaShelf({required this.items, required this.onOpen, super.key});
  final List<MediaItem> items;
  final void Function(MediaItem) onOpen;

  @override
  Widget build(BuildContext context) {
    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    return ShelfRow(
      height: shelfHeight(context),
      itemWidth: tileSize(context),
      itemCount: items.length,
      padding: EdgeInsets.symmetric(horizontal: g),
      itemBuilder: (_, i) => MediaTile(item: items[i], onTap: () => onOpen(items[i])),
    );
  }
}

/// Compact tile for the Continue grid: art 48 + title (spec 03 §5.4).
class QuickTile extends ConsumerWidget {
  const QuickTile({required this.title, required this.art, required this.onTap, this.onPlay, this.onMenu, super.key});
  final String title;
  final String? art;
  final VoidCallback onTap;
  final VoidCallback? onPlay;
  final void Function(Offset?)? onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return Material(
      color: c.surface1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.card),
        side: BorderSide(color: c.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onMenu == null ? null : () => onMenu!(null),
        onSecondaryTapDown: onMenu == null ? null : (d) => onMenu!(d.globalPosition),
        child: _HoverPlay(
          onPlay: onPlay,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(Space.s),
                child: ArtworkImage(url: art, size: 44),
              ),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.subhead.weight(600).copyWith(color: c.text1),
                ),
              ),
              const SizedBox(width: Space.s),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoverPlay extends StatefulWidget {
  const _HoverPlay({required this.child, this.onPlay});
  final Widget child;
  final VoidCallback? onPlay;

  @override
  State<_HoverPlay> createState() => _HoverPlayState();
}

class _HoverPlayState extends State<_HoverPlay> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: Stack(
      alignment: Alignment.centerRight,
      children: [
        widget.child,
        if (_hover && widget.onPlay != null)
          Padding(
            padding: const EdgeInsets.only(right: Space.s),
            child: PlayButton(playing: false, size: 32, onPressed: widget.onPlay),
          ),
      ],
    ),
  );
}

/// Grid with fixed-height children laid out in [columns].
class QuickGrid extends StatelessWidget {
  const QuickGrid({required this.children, required this.columns, this.rowHeight = 60, super.key});
  final List<Widget> children;
  final int columns;
  final double rowHeight;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: Space.s),
          child: SizedBox(
            height: rowHeight,
            child: Row(
              children: [
                for (var j = 0; j < columns; j++) ...[if (j > 0) const SizedBox(width: Space.s), Expanded(child: i + j < children.length ? children[i + j] : const SizedBox.shrink())],
              ],
            ),
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

/// Today's pick (spec 03 §5.3): cover-tinted card, strict two-column grid.
/// Right column is exactly the art's height: why/title/meta on top, the
/// Play pill and Save at the bottom.
class HeroCard extends ConsumerWidget {
  const HeroCard({required this.item, required this.why, required this.onOpen, required this.onPlay, this.saved = false, this.onSave, this.onQueue, this.onDismiss, super.key});
  final MediaItem item;
  final String why;
  final VoidCallback onOpen;
  final VoidCallback onPlay;
  final bool saved;
  final VoidCallback? onSave;
  final VoidCallback? onQueue;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= Layout.compactMax;
    final kind = switch (item) {
      AlbumItem(:final album) => album.kind.label,
      PlaylistItem() => 'Playlist',
      ArtistItem() => 'Artist',
      TrackItem() => 'Song',
    };
    final meta = <String>[
      switch (item) {
        AlbumItem(:final album) => album.artistLine,
        TrackItem(:final track) => track.artistLine,
        PlaylistItem(:final playlist) => playlist.subtitle ?? '',
        ArtistItem() => '',
      },
      if (item case TrackItem(:final track) when track.albumTitle != null && track.albumTitle != track.title) track.albumTitle!,
      if (item case TrackItem(:final track) when track.durationMs != null) formatClock(Duration(milliseconds: track.durationMs!)) else kind,
    ].where((e) => e.isNotEmpty).join('  •  ');

    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: c.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(YIcons.waveform, size: 13, color: c.text2),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              why,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TypeScale.footnote.copyWith(color: c.text2),
            ),
          ),
        ],
      ),
    );
    Widget dismiss(double size) => Tooltip(
      message: 'Not interested',
      child: Semantics(
        button: true,
        label: 'Not interested',
        child: Material(
          color: Colors.transparent,
          shape: CircleBorder(side: BorderSide(color: c.line)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onDismiss,
            child: SizedBox.square(
              dimension: size,
              child: Icon(YIcons.close, size: size * 0.4, color: c.text2),
            ),
          ),
        ),
      ),
    );
    final buttons = Wrap(
      spacing: Space.s,
      runSpacing: Space.s,
      children: [
        YButton(label: 'Play', icon: YIcons.play, onPressed: onPlay),
        if (onQueue != null) YButton(label: 'Queue', icon: YIcons.queue, kind: YButtonKind.outline, onPressed: onQueue),
        if (onSave != null) YButton(label: saved ? 'Saved' : 'Save', icon: saved ? YIcons.checkCircle : YIcons.add, kind: YButtonKind.outline, onPressed: onSave),
        if (wide && onDismiss != null) dismiss(44),
      ],
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        chip,
        SizedBox(height: wide ? Space.l : Space.m),
        Text(
          item.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: (wide ? TypeScale.display.copyWith(fontSize: 46, height: 1.05) : TypeScale.title1.copyWith(fontSize: 26, height: 1.1)).copyWith(color: c.text1),
        ),
        const SizedBox(height: Space.m),
        Text(
          meta,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: (wide ? TypeScale.headline.weight(430) : TypeScale.callout).copyWith(color: c.text2),
        ),
        SizedBox(height: wide ? Space.xxl : Space.l),
        buttons,
      ],
    );
    final artSize = wide ? (w >= Layout.expandedMin ? 300.0 : 220.0) : 96.0;
    final art = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(wide ? Radii.artLarge : Radii.art),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 14))],
      ),
      child: ArtworkImage(url: item.artworkUrl, size: artSize, radius: wide ? Radii.artLarge : Radii.art, circle: item is ArtistItem),
    );

    return Semantics(
      button: true,
      label: "Today's pick: ${item.title}, $meta",
      child: Material(
        color: c.surface1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.sheet),
          side: BorderSide(color: c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          onLongPress: () => showItemMenu(context, ref, item),
          onSecondaryTapDown: (d) => showItemMenu(context, ref, item, at: d.globalPosition),
          child: Padding(
            padding: EdgeInsets.all(wide ? Space.xxl : Space.l),
            child: wide
                ? Row(
                    children: [
                      Expanded(child: text),
                      const SizedBox(width: Space.xxl),
                      art,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          art,
                          const SizedBox(width: Space.l),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (onDismiss == null)
                                  chip
                                else
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Align(alignment: Alignment.centerLeft, child: chip),
                                      ),
                                      dismiss(32),
                                    ],
                                  ),
                                const SizedBox(height: Space.s),
                                Text(
                                  item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TypeScale.title2.copyWith(color: c.text1, height: 1.15),
                                ),
                                const SizedBox(height: Space.xs),
                                Text(
                                  meta,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TypeScale.subhead.copyWith(color: c.text2),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: Space.l),
                      buttons,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Tinted hero for album/playlist/mix pages (spec 02 §8 `CollectionHeader`).
/// Cover size on album and playlist pages for a screen [width].
double collectionArtSize(double width) => width >= Layout.expandedMin ? 260 : 236;

class CollectionHeader extends ConsumerWidget {
  const CollectionHeader({
    required this.title,
    required this.eyebrow,
    required this.actions,
    this.art,
    this.artUrl,
    this.subtitle,
    this.onSubtitle,
    this.stats,
    this.description,
    this.glowColors,
    super.key,
  });
  final String title;
  final String eyebrow;

  /// Glow colours for art that isn't a cover, like the smart lists' tiles.
  final List<Color>? glowColors;
  final Widget? art;
  final String? artUrl;
  final String? subtitle;
  final VoidCallback? onSubtitle;
  final String? stats;
  final String? description;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= Layout.compactMax;
    final g = Layout.gutter(w);
    ref.watch(settingsTickProvider);
    final tintOn = artUrl != null && ref.read(servicesProvider).settings.get(Settings.coverTint);
    final palette = tintOn ? ref.watch(paletteProvider(artUrl!)).value : null;
    final t = Tint.from(palette, c);
    final glow = glowColors ?? (artUrl == null ? null : ref.watch(coverGlowProvider(artUrl!)));
    final artSize = collectionArtSize(w);
    // The cover floats on the page's glow with a deep soft shadow.
    final artWidget = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.artLarge),
        boxShadow: const [BoxShadow(color: Color(0x8C000000), blurRadius: 40, spreadRadius: -8, offset: Offset(0, 20))],
      ),
      child: art ?? ArtworkImage(url: artUrl, size: artSize, radius: Radii.artLarge),
    );
    final align = wide ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final textAlign = wide ? TextAlign.start : TextAlign.center;
    final text = Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          eyebrow,
          style: TypeScale.footnote.weight(650).copyWith(color: c.text2),
        ),
        const SizedBox(height: Space.xs),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: (wide && w >= 600 ? TypeScale.display : TypeScale.title1).copyWith(color: c.text1, height: 1.08),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: Space.xs),
          GestureDetector(
            onTap: onSubtitle,
            child: Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TypeScale.headline.weight(650).copyWith(color: onSubtitle == null ? c.text2 : t.accent),
            ),
          ),
        ],
        if (stats != null) ...[
          const SizedBox(height: Space.xs),
          Text(
            stats!,
            textAlign: textAlign,
            style: TypeScale.subhead.copyWith(color: c.text2),
          ),
        ],
        if (description != null && description!.isNotEmpty) ...[
          const SizedBox(height: Space.s),
          Text(
            description!,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: textAlign,
            style: TypeScale.subhead.copyWith(color: c.text2),
          ),
        ],
        const SizedBox(height: Space.l),
        Wrap(spacing: Space.s, runSpacing: Space.s, alignment: wide ? WrapAlignment.start : WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
      ],
    );
    return Stack(
      children: [
        // The cover's own colours glow behind it (an image, not a gradient:
        // Impeller bands alpha fades).
        // As tall as the header, so it has faded out where the header ends: a
        // taller one was cut off in a hard line on wide windows.
        Positioned.fill(child: ArtGlow(height: null, colors: glow)),
        // Full width: a Stack gives its child loose constraints, and without
        // this the column shrank to its widest child and sat left of centre.
        SizedBox(
          width: double.infinity,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(g, 60, g, Space.xl),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        artWidget,
                        const SizedBox(width: Space.xxl),
                        Expanded(child: text),
                      ],
                    )
                  : Column(
                      children: [
                        artWidget,
                        const SizedBox(height: Space.xl),
                        text,
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Thick progress bar: 4 px at rest, 10 px while touched, buffered range,
/// times riding above the thumb while scrubbing (spec 02 §1).
class ProgressBar extends StatefulWidget {
  const ProgressBar({
    required this.position,
    required this.duration,
    required this.onSeek,
    this.buffered = Duration.zero,
    this.color,
    this.trackColor,
    this.showTimes = true,
    this.loopA,
    this.loopB,
    super.key,
  });
  final Duration position;
  final Duration duration;
  final Duration buffered;
  final ValueChanged<Duration> onSeek;
  final Color? color;
  final Color? trackColor;
  final bool showTimes;
  final Duration? loopA;
  final Duration? loopB;

  @override
  State<ProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<ProgressBar> {
  double? _drag;
  bool _hover = false;
  double? _hoverX;

  double get _frac => widget.duration.inMilliseconds == 0 ? 0 : (widget.position.inMilliseconds / widget.duration.inMilliseconds).clamp(0, 1);

  Duration _at(double f) => Duration(milliseconds: (widget.duration.inMilliseconds * f.clamp(0, 1)).round());

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = widget.color ?? c.accentText;
    final track = widget.trackColor ?? c.text1.withValues(alpha: 0.18);
    final active = _drag != null;
    final f = _drag ?? _frac;
    final bufF = widget.duration.inMilliseconds == 0 ? 0.0 : (widget.buffered.inMilliseconds / widget.duration.inMilliseconds).clamp(0.0, 1.0);
    final thickness = active ? 10.0 : (_hover ? 6.0 : 4.0);
    return Semantics(
      slider: true,
      label: 'Song position',
      value: '${formatClock(_at(f))} of ${formatClock(widget.duration)}',
      increasedValue: '${formatClock(_at(f) + const Duration(seconds: 10))} of ${formatClock(widget.duration)}',
      decreasedValue: '${formatClock(_at(f) - const Duration(seconds: 10) < Duration.zero ? Duration.zero : _at(f) - const Duration(seconds: 10))} of ${formatClock(widget.duration)}',
      onIncrease: () => widget.onSeek(widget.position + const Duration(seconds: 10)),
      onDecrease: () => widget.onSeek(widget.position - const Duration(seconds: 10)),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          double frac(double dx) => (dx / w).clamp(0.0, 1.0);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _hover = true),
                onExit: (_) => setState(() {
                  _hover = false;
                  _hoverX = null;
                }),
                onHover: (e) => setState(() => _hoverX = e.localPosition.dx),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (d) => setState(() => _drag = frac(d.localPosition.dx)),
                  onHorizontalDragUpdate: (d) => setState(() => _drag = frac(d.localPosition.dx)),
                  onHorizontalDragEnd: (_) {
                    widget.onSeek(_at(_drag ?? _frac));
                    setState(() => _drag = null);
                  },
                  onTapUp: (d) => widget.onSeek(_at(frac(d.localPosition.dx))),
                  child: SizedBox(
                    height: 28,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.centerLeft,
                      children: [
                        AnimatedContainer(
                          duration: Motion.micro,
                          height: thickness,
                          decoration: BoxDecoration(color: track, borderRadius: BorderRadius.circular(thickness)),
                        ),
                        // Fills snap instead of tweening: a tween on every
                        // position tick kept the app redrawing ~30 times a second.
                        Container(
                          height: thickness,
                          width: w * bufF,
                          decoration: BoxDecoration(color: c.text3.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(thickness)),
                        ),
                        if (widget.loopA != null && widget.loopB != null && widget.duration > Duration.zero)
                          Positioned(
                            left: w * widget.loopA!.inMilliseconds / widget.duration.inMilliseconds,
                            width: w * (widget.loopB! - widget.loopA!).inMilliseconds / widget.duration.inMilliseconds,
                            child: Container(
                              height: thickness + 6,
                              decoration: BoxDecoration(
                                border: Border.all(color: color),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        Container(
                          height: thickness,
                          width: w * f,
                          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(thickness)),
                        ),
                        if (_hoverX != null && _drag == null && widget.duration > Duration.zero) ...[
                          // Where a click would land, and the time there.
                          Positioned(
                            left: _hoverX!.clamp(0, w) - 1,
                            child: Container(width: 2, height: thickness + 4, color: c.text1.withValues(alpha: 0.6)),
                          ),
                          Positioned(
                            left: (_hoverX! - 26).clamp(0, w - 52),
                            top: -24,
                            child: Container(
                              width: 52,
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              decoration: BoxDecoration(color: c.text1, borderRadius: BorderRadius.circular(Radii.control)),
                              child: Text(formatClock(_at(frac(_hoverX!))), style: TypeScale.time.copyWith(color: c.bg)),
                            ),
                          ),
                        ],
                        if (active)
                          Positioned(
                            left: (w * f - 24).clamp(0, w - 48),
                            top: -20,
                            child: Text(
                              formatClock(_at(f)),
                              style: TypeScale.time.weight(650).copyWith(color: c.text1),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.showTimes)
                Row(
                  children: [
                    Text(formatClock(_at(f)), style: TypeScale.time.copyWith(color: widget.trackColor == null ? c.text2 : color.withValues(alpha: 0.85))),
                    const Spacer(),
                    Text(
                      widget.duration == Duration.zero ? '–:––' : formatClock(widget.duration),
                      style: TypeScale.time.copyWith(color: widget.trackColor == null ? c.text2 : color.withValues(alpha: 0.85)),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
