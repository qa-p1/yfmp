import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../engine/models.dart';
import '../../engine/youtube/youtube_music.dart';
import 'nav.dart';
import 'toast.dart';

/// True when an album name only repeats the song title (most singles).
bool sameName(String? album, String title) => album != null && album.trim().toLowerCase() == title.trim().toLowerCase();

/// The album part of a credit line, or null when it would add nothing.
String? albumCredit(Track t, {bool hideAlbum = false}) {
  if (hideAlbum || t.albumTitle == null || t.albumTitle!.trim().isEmpty) return null;
  return sameName(t.albumTitle, t.title) ? null : t.albumTitle;
}

/// Finds the page for a name-only artist credit: an exact name match from
/// YouTube Music's artist search, else its first result. Null when none.
Future<String?> resolveArtistId(YouTubeMusic yt, String name) async {
  final r = await yt.search(name, filter: SearchFilter.artists);
  final key = name.trim().toLowerCase();
  return (r.artists.where((a) => a.name.trim().toLowerCase() == key).firstOrNull ?? r.artists.firstOrNull)?.id;
}

/// Same for an album known only by title (and maybe artist).
Future<String?> resolveAlbumId(YouTubeMusic yt, String title, String? artist) async {
  final r = await yt.search([title, ?artist].join(' '), filter: SearchFilter.albums);
  final key = title.trim().toLowerCase();
  return (r.albums.where((a) => a.title.trim().toLowerCase() == key).firstOrNull ?? r.albums.firstOrNull)?.id;
}

/// "Artist, Artist · Album" where every name opens its page (ANM parity).
/// Credits without an id are looked up on tap and open the page directly,
/// never a search screen. Taps on the names don't reach the row behind;
/// only a tap on a name's own letters counts, anywhere else is the row's.
class CreditLine extends ConsumerStatefulWidget {
  const CreditLine({required this.track, required this.style, this.linkColor, this.hideAlbum = false, this.prefix, this.suffix, this.maxLines = 1, this.textAlign, this.underlined = false, super.key});

  final Track track;
  final TextStyle style;

  /// Colour while hovered; defaults to the text colour.
  final Color? linkColor;
  final bool hideAlbum;

  /// Plain text before/after the credits (e.g. "Song · ").
  final String? prefix;
  final String? suffix;
  final int maxLines;
  final TextAlign? textAlign;

  /// Always underline the names (the players), so they read as links.
  /// Elsewhere, such as song rows, names underline only while hovered.
  final bool underlined;

  @override
  ConsumerState<CreditLine> createState() => _CreditLineState();
}

class _CreditLineState extends ConsumerState<CreditLine> {
  final _recognizers = <TapGestureRecognizer>[];
  int? _hover;
  bool _busy = false;

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  Future<void> _open(String label, String? id, Future<String?> Function() resolve, void Function(String) go) async {
    if (id != null) return go(id);
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final found = await resolve();
      if (!mounted) return;
      if (found == null) {
        showToast('Couldn’t find a page for “$label”');
      } else {
        go(found);
      }
    } on Object {
      showToast('Couldn’t open “$label” right now');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    final t = widget.track;
    YouTubeMusic yt() => ref.read(servicesProvider).yt;
    final base = widget.style;
    final spans = <InlineSpan>[];
    var n = 0;

    InlineSpan link(String label, VoidCallback onTap) {
      final i = n++;
      final r = TapGestureRecognizer()..onTap = onTap;
      _recognizers.add(r);
      final hovered = _hover == i;
      final color = hovered ? widget.linkColor ?? base.color : base.color;
      // In the players, always underlined, faintly, so a name reads as
      // something to tap; elsewhere only under a pointer.
      return TextSpan(
        text: label,
        recognizer: r,
        mouseCursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = i),
        onExit: (_) => setState(() => _hover = null),
        style: base.copyWith(
          color: color,
          decoration: widget.underlined || hovered ? TextDecoration.underline : TextDecoration.none,
          decorationColor: color?.withValues(alpha: hovered ? 1 : 0.45),
          decorationThickness: 1,
        ),
      );
    }

    if (widget.prefix != null) spans.add(TextSpan(text: widget.prefix));
    final artists = t.artists.where((a) => a.name.trim().isNotEmpty).toList();
    if (artists.isEmpty) spans.add(const TextSpan(text: 'Unknown artist'));
    for (final (i, a) in artists.indexed) {
      if (i > 0) spans.add(const TextSpan(text: ', '));
      spans.add(link(a.name, () => _open(a.name, a.id, () => resolveArtistId(yt(), a.name), context.openArtist)));
    }
    final album = albumCredit(t, hideAlbum: widget.hideAlbum);
    if (album != null) {
      final id = t.albumId != null && !t.albumId!.startsWith('local') ? t.albumId : null;
      spans
        ..add(const TextSpan(text: ' · '))
        ..add(link(album, () => _open(album, id, () => resolveAlbumId(yt(), album, t.primaryArtist), context.openAlbum)));
    }
    if (widget.suffix != null) spans.add(TextSpan(text: widget.suffix));

    return AnimatedOpacity(
      opacity: _busy ? 0.5 : 1,
      duration: const Duration(milliseconds: 150),
      child: Text.rich(
        TextSpan(style: base, children: spans),
        maxLines: widget.maxLines,
        overflow: TextOverflow.ellipsis,
        textAlign: widget.textAlign,
      ),
    );
  }
}
