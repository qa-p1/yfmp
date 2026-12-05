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
import 'credits.dart';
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
          borderRadius: BorderRadius.circular(Radii.art),
          onTap: onTap,
          onLongPress: () {
            HapticFeedback.lightImpact();
            showItemMenu(context, ref, item);
          },
          onSecondaryTapDown: (d) => showItemMenu(context, ref, item, at: d.globalPosition),
          child: Column(
            crossAxisAlignment: circle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              artOverride ?? ArtworkImage(url: item.artworkUrl, size: s, radius: Radii.art, circle: circle),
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
      borderRadius: BorderRadius.circular(Radii.artSmall + 2),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onMenu == null ? null : () => onMenu!(null),
        onSecondaryTapDown: onMenu == null ? null : (d) => onMenu!(d.globalPosition),
        child: _HoverPlay(
          onPlay: onPlay,
          child: Row(
            children: [
              ArtworkImage(url: art, size: 48, radius: 0),
              const SizedBox(width: Space.m),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.subhead.copyWith(color: c.text1, fontWeight: FontWeight.w600),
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
  const QuickGrid({required this.children, required this.columns, this.rowHeight = 48, super.key});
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
  const HeroCard({required this.item, required this.why, required this.onOpen, required this.onPlay, this.saved = false, this.onSave, super.key});
  final MediaItem item;
  final String why;
  final VoidCallback onOpen;
  final VoidCallback onPlay;
  final bool saved;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final wide = MediaQuery.sizeOf(context).width >= Layout.expandedMin;
    final art = wide ? Layout.heroArtExpanded : Layout.heroArtCompact;
    final palette = item.artworkUrl == null ? null : ref.watch(paletteProvider(item.artworkUrl!)).value;
    ref.watch(settingsTickProvider);
    final tintOn = ref.read(servicesProvider).settings.get(Settings.coverTint);
    final t = Tint.from(tintOn ? palette : null, c, hero: true);
    final kind = switch (item) {
      AlbumItem(:final album) => album.kind.label,
      PlaylistItem() => 'Playlist',
      ArtistItem() => 'Artist',
      TrackItem() => 'Song',
    };
    final meta = [
      switch (item) {
        AlbumItem(:final album) => album.artistLine,
        TrackItem(:final track) => track.artistLine,
        PlaylistItem(:final playlist) => playlist.subtitle ?? '',
        ArtistItem() => '',
      },
      kind,
    ].where((e) => e.isNotEmpty).join(' · ');
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Semantics(
        button: true,
        label: "Today's pick: ${item.title}, $meta",
        child: AnimatedContainer(
          duration: context.reduceMotion ? Duration.zero : Motion.player,
          decoration: BoxDecoration(gradient: t.diagonal, borderRadius: BorderRadius.circular(Radii.card)),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(Radii.card),
              onTap: onOpen,
              onLongPress: () => showItemMenu(context, ref, item),
              onSecondaryTapDown: (d) => showItemMenu(context, ref, item, at: d.globalPosition),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SizedBox(
                  height: art,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ArtworkImage(url: item.artworkUrl, size: art, radius: Radii.art, circle: item is ArtistItem),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              why,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TypeScale.footnote.copyWith(color: t.accent, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TypeScale.title2.copyWith(color: t.text1, height: 24 / 20),
                            ),
                            const SizedBox(height: 2),
                            switch (item) {
                              TrackItem(:final track) => CreditLine(
                                track: track,
                                hideAlbum: true,
                                suffix: ' · $kind',
                                style: TypeScale.callout.copyWith(color: t.text2, height: 18 / 14),
                                linkColor: t.text1,
                              ),
                              AlbumItem(:final album) => CreditLine(
                                track: Track(id: album.id, title: album.title, artists: album.artists),
                                hideAlbum: true,
                                suffix: ' · $kind',
                                style: TypeScale.callout.copyWith(color: t.text2, height: 18 / 14),
                                linkColor: t.text1,
                              ),
                              _ => Text(
                                meta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TypeScale.callout.copyWith(color: t.text2, height: 18 / 14),
                              ),
                            },
                            const Spacer(),
                            Row(
                              children: [
                                YButton(label: 'Play', icon: YIcons.play, compact: true, onPressed: onPlay),
                                const Spacer(),
                                if (onSave != null)
                                  YIconButton(
                                    icon: saved ? YIcons.checkCircle : YIcons.addToPlaylist,
                                    label: saved ? 'Saved' : 'Save to library',
                                    color: saved ? t.accent : t.text1,
                                    onPressed: onSave,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tinted hero for album/playlist/mix pages (spec 02 §8 `CollectionHeader`).
class CollectionHeader extends ConsumerWidget {
  const CollectionHeader({required this.title, required this.eyebrow, required this.actions, this.art, this.artUrl, this.subtitle, this.onSubtitle, this.stats, this.description, super.key});
  final String title;
  final String eyebrow;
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
    final tintOn = ref.read(servicesProvider).settings.get(Settings.coverTint);
    final palette = artUrl == null || !tintOn ? null : ref.watch(paletteProvider(artUrl!)).value;
    final t = Tint.from(palette, c);
    final artSize = w >= Layout.expandedMin ? 280.0 : 240.0;
    final artWidget = art ?? ArtworkImage(url: artUrl, size: artSize, radius: Radii.artLarge);
    final text = Column(
      crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: TypeScale.micro.copyWith(color: c.text2, letterSpacing: 1.2, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: Space.xs),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style: (wide && w >= 600 ? TypeScale.display : TypeScale.title1).copyWith(color: c.text1),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: Space.xs),
          GestureDetector(
            onTap: onSubtitle,
            child: Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TypeScale.headline.copyWith(color: onSubtitle == null ? c.text2 : t.accent),
            ),
          ),
        ],
        if (stats != null) ...[const SizedBox(height: Space.xs), Text(stats!, style: TypeScale.subhead.copyWith(color: c.text2))],
        if (description != null && description!.isNotEmpty) ...[
          const SizedBox(height: Space.s),
          Text(
            description!,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: wide ? TextAlign.start : TextAlign.center,
            style: TypeScale.subhead.copyWith(color: c.text2),
          ),
        ],
        const SizedBox(height: Space.l),
        Wrap(spacing: Space.s, runSpacing: Space.s, alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
      ],
    );
    // The cover, blurred wide behind the header and melting into the page
    // (Apple Music style). Kept soft: the page colour washes over it.
    final dark = c.brightness == Brightness.dark;
    return Stack(
      children: [
        if (artUrl != null && tintOn)
          Positioned.fill(
            child: ShaderMask(
              shaderCallback: (r) =>
                  const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)], stops: [0, 0.55, 1]).createShader(r),
              blendMode: BlendMode.dstIn,
              child: Opacity(
                opacity: dark ? 0.55 : 0.5,
                child: BlurredArt(url: artUrl, sigma: 80, base: c.bg),
              ),
            ),
          )
        else
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [t.top, c.bg]),
              ),
            ),
          ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(g, 56, g, Space.xl),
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
                        AnimatedContainer(
                          duration: Motion.micro,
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
                        AnimatedContainer(
                          duration: Motion.micro,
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
                              style: TypeScale.time.copyWith(color: c.text1, fontWeight: FontWeight.w700),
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
