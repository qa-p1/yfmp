import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/colors.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../engine/models.dart';
import '../../engine/youtube/youtube_music.dart';

/// First run (spec 03 §4): welcome, pick artists (skippable), you're in.
/// No permissions are asked here.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  final _picked = <String, ArtistSummary>{};
  final _query = TextEditingController();
  Timer? _debounce;
  List<ArtistSummary>? _results;
  bool _searching = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQuery(String q) {
    _debounce?.cancel();
    if (q.trim().isEmpty) {
      setState(() => _results = null);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      setState(() => _searching = true);
      try {
        final r = await ref.read(servicesProvider).yt.search(q.trim(), filter: SearchFilter.artists);
        if (mounted && _query.text.trim() == q.trim()) setState(() => _results = r.artists);
      } on Object {
        if (mounted) setState(() => _results = const []);
      } finally {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  Future<void> _finish() async {
    final s = ref.read(servicesProvider);
    await s.db.kvSet('onboarded', '1');
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: context.reduceMotion ? Duration.zero : Motion.standard,
          child: switch (_step) {
            0 => _welcome(c),
            1 => _artists(c),
            _ => _done(c),
          },
        ),
      ),
    );
  }

  Widget _centered(List<Widget> children) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Padding(
        padding: const EdgeInsets.all(Space.xxl),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      ),
    ),
  );

  Widget _welcome(YColors c) => KeyedSubtree(
    key: const ValueKey(0),
    child: _centered([
      Icon(YIcons.waveform, size: 56, color: c.accentText),
      const SizedBox(height: Space.l),
      Text(
        'YFMP',
        textAlign: TextAlign.center,
        style: TypeScale.display.copyWith(color: c.text1),
      ),
      const SizedBox(height: Space.s),
      Text(
        'Your music, everywhere you are.',
        textAlign: TextAlign.center,
        style: TypeScale.headline.copyWith(color: c.text2),
      ),
      const SizedBox(height: Space.x4),
      YButton(label: 'Get started', onPressed: () => setState(() => _step = 1)),
    ]),
  );

  Widget _artists(YColors c) {
    final home = ref.watch(homeProvider);
    final popular = home.value?.popularArtists ?? const <ArtistSummary>[];
    final list = _results ?? popular;
    // On first run Home is still loading here; say so instead of looking empty.
    final loading = _results == null && popular.isEmpty && home.isLoading;
    final w = MediaQuery.sizeOf(context).width;
    final cols = (w.clamp(0, 960) / 132).floor().clamp(3, 8);
    final tile = (w.clamp(0, 960) - Space.xl * 2 - Space.l * (cols - 1)) / cols;
    return KeyedSubtree(
      key: const ValueKey(1),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pick artists you like', style: TypeScale.title1.copyWith(color: c.text1)),
                    const SizedBox(height: Space.xs),
                    Text('We’ll use them to fill Home until you’ve played a few songs.', style: TypeScale.body.copyWith(color: c.text2)),
                    const SizedBox(height: Space.l),
                    TextField(
                      controller: _query,
                      onChanged: _onQuery,
                      decoration: InputDecoration(
                        hintText: 'Search artists',
                        prefixIcon: Icon(YIcons.search, color: c.text2),
                        suffixIcon: _searching
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                              )
                            : null,
                        filled: true,
                        fillColor: c.surface2,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.control), borderSide: BorderSide.none),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: loading
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 2.5)),
                            const SizedBox(height: Space.l),
                            Text('Finding popular artists…', style: TypeScale.body.copyWith(color: c.text2)),
                          ],
                        ),
                      )
                    : list.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(Space.xl),
                          child: Text(
                            _results != null ? 'No artists found.' : 'Search for an artist, or skip this step.',
                            textAlign: TextAlign.center,
                            style: TypeScale.body.copyWith(color: c.text2),
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(Space.xl),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: Space.l, crossAxisSpacing: Space.l, mainAxisExtent: tile + Space.s + 44),
                        itemCount: list.length,
                        itemBuilder: (_, i) {
                          final a = list[i];
                          final on = _picked.containsKey(a.id);
                          return Semantics(
                            button: true,
                            selected: on,
                            label: a.name,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(Radii.card),
                              onTap: () => setState(() => on ? _picked.remove(a.id) : _picked[a.id] = a),
                              child: LayoutBuilder(
                                builder: (_, box) => Column(
                                  children: [
                                    Stack(
                                      children: [
                                        _ArtistPhoto(artist: a, size: box.maxWidth),
                                        if (on)
                                          Positioned.fill(
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent.withValues(alpha: 0.55)),
                                              child: Icon(YIcons.check, color: c.onAccent, size: 36),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: Space.s),
                                    Text(
                                      a.name,
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      style: TypeScale.callout.copyWith(color: c.text1),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(Space.xl),
                child: SizedBox(
                  width: double.infinity,
                  child: YButton(
                    label: _picked.isEmpty ? 'Skip' : 'Continue with ${_picked.length}',
                    kind: _picked.isEmpty ? YButtonKind.secondary : YButtonKind.primary,
                    onPressed: () async {
                      final s = ref.read(servicesProvider);
                      // The mixes rebuild outlives this screen: invalidate through the container, not ref.
                      final container = ProviderScope.containerOf(context, listen: false);
                      await s.library.setTasteSeeds(_picked.values.toList());
                      for (final a in _picked.values) {
                        await s.library.setArtistFollowed(a, true);
                      }
                      if (_picked.isNotEmpty) unawaited(s.mixes.rebuild().then((_) => container.invalidate(mixesProvider)));
                      if (mounted) setState(() => _step = 2);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _done(YColors c) {
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: Space.l),
      child: Row(
        children: [
          Icon(icon, color: c.accentText),
          const SizedBox(width: Space.l),
          Expanded(
            child: Text(text, style: TypeScale.body.copyWith(color: c.text1)),
          ),
        ],
      ),
    );
    return KeyedSubtree(
      key: const ValueKey(2),
      child: _centered([
        Text('You’re in', style: TypeScale.title1.copyWith(color: c.text1)),
        const SizedBox(height: Space.xl),
        line(YIcons.download, 'Download songs to play them without internet.'),
        line(YIcons.lyrics, 'Follow along with synced lyrics.'),
        line(YIcons.devices, 'Turn on sync later to use YFMP on all your devices.'),
        const SizedBox(height: Space.l),
        YButton(label: 'Start listening', onPressed: _finish),
      ]),
    );
  }
}

/// Chart-derived artists come without photos; fetch each one's page lazily.
class _ArtistPhoto extends ConsumerWidget {
  const _ArtistPhoto({required this.artist, required this.size});
  final ArtistSummary artist;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = artist.thumbnailUrl ?? ref.watch(artistProvider(artist.id)).value?.summary.thumbnailUrl;
    return ArtworkImage(url: url, size: size, circle: true);
  }
}
