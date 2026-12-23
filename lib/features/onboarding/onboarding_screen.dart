import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yf_kit/yf_kit.dart' show YfWordmark;

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/springs.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../engine/models.dart';
import '../../engine/youtube/youtube_music.dart';
import '../common/art_glow.dart';

/// What the first-run picker needs from the app, so it can be tested
/// without the whole service graph.
abstract interface class OnboardingActions {
  Future<List<ArtistSummary>> searchArtists(String query);

  /// Saves [picks] (possibly none) as taste seeds and follows, and marks
  /// first run done.
  Future<void> finish(List<ArtistSummary> picks);
}

class _ServiceOnboarding implements OnboardingActions {
  _ServiceOnboarding(this.ref);
  final Ref ref;

  @override
  Future<List<ArtistSummary>> searchArtists(String query) async => (await ref.read(servicesProvider).yt.search(query, filter: SearchFilter.artists)).artists;

  @override
  Future<void> finish(List<ArtistSummary> picks) async {
    final s = ref.read(servicesProvider);
    await s.library.setTasteSeeds(picks);
    for (final a in picks) {
      await s.library.setArtistFollowed(a, true);
    }
    // The rebuilds outlive the screen; this provider's ref lives on. Home was
    // loaded before anything was picked, so it starts over from the picks.
    if (picks.isNotEmpty) {
      unawaited(s.mixes.rebuild().then((_) => ref.invalidate(mixesProvider)));
      unawaited(ref.read(homeProvider.notifier).refresh(silent: true));
      ref.invalidate(personalHomeProvider);
    }
    await s.db.kvSet('onboarded', '1');
  }
}

final onboardingActionsProvider = Provider<OnboardingActions>(_ServiceOnboarding.new);

/// Artists to suggest before the person searches: Home's popular artists.
final onboardingArtistsProvider = Provider<AsyncValue<List<ArtistSummary>>>((ref) => ref.watch(homeProvider).whenData((h) => h.popularArtists));

/// First run (spec 03 §4): straight onto picking artists, with Skip always
/// in reach. No welcome or summary screens, and no permissions asked.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _picked = <String, ArtistSummary>{};
  final _query = TextEditingController();
  Timer? _debounce;
  List<ArtistSummary>? _results;
  bool _searching = false;
  bool _searchFailed = false;
  bool _saving = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQuery(String q) {
    _debounce?.cancel();
    if (q.trim().isEmpty) {
      setState(() {
        _results = null;
        _searchFailed = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      setState(() => _searching = true);
      try {
        final r = await ref.read(onboardingActionsProvider).searchArtists(q.trim());
        if (mounted && _query.text.trim() == q.trim()) {
          setState(() {
            _results = r;
            _searchFailed = false;
          });
        }
      } on Object {
        // Offline: say so, not "no artists found".
        if (mounted && _query.text.trim() == q.trim()) {
          setState(() {
            _results = const [];
            _searchFailed = true;
          });
        }
      } finally {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  void _toggle(ArtistSummary a) {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _picked.containsKey(a.id) ? _picked.remove(a.id) : _picked[a.id] = a);
  }

  Future<void> _finish({required bool skip}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(onboardingActionsProvider).finish(skip ? const [] : _picked.values.toList());
      if (mounted) context.go('/home');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final popular = ref.watch(onboardingArtistsProvider);
    final list = _results ?? popular.value ?? const <ArtistSummary>[];
    // On first run Home is still loading here; say so instead of looking empty.
    final loading = _results == null && list.isEmpty && popular.isLoading && !popular.hasError;
    final w = MediaQuery.sizeOf(context).width.clamp(0.0, 760.0);
    final g = Layout.gutter(w);
    final cols = (w / 124).floor().clamp(3, 6);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          Positioned(left: 0, right: 0, top: 0, child: const ArtGlow()),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: CustomScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(g, Space.s, g - Space.s, 0),
                        child: Row(
                          children: [
                            const YfWordmark('yfmp'),
                            const Spacer(),
                            YButton(
                              key: const ValueKey('onboarding-skip'),
                              label: 'Skip',
                              kind: YButtonKind.tertiary,
                              compact: true,
                              onPressed: _saving ? null : () => _finish(skip: true),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(g, Space.xl, g, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text('Pick a few artists', style: TypeScale.largeTitle.copyWith(color: c.text1)),
                            ),
                            const SizedBox(height: Space.s),
                            Text('Home starts from them until you’ve played a few songs. You can skip this.', style: TypeScale.body.copyWith(color: c.text2)),
                            const SizedBox(height: Space.xl),
                            _SearchField(controller: _query, onChanged: _onQuery, searching: _searching),
                          ],
                        ),
                      ),
                    ),
                    if (loading)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 2.5, color: c.text1)),
                              const SizedBox(height: Space.l),
                              Text('Finding popular artists…', style: TypeScale.body.copyWith(color: c.text2)),
                            ],
                          ),
                        ),
                      )
                    else if (list.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(Space.xl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  switch ((_results != null, _searchFailed || (_results == null && popular.hasError))) {
                                    (_, true) => 'Couldn’t reach YouTube Music. Check your connection, or skip this for now.',
                                    (true, false) => 'No artists found. Try another name.',
                                    (false, false) => 'Search for an artist, or skip this step.',
                                  },
                                  textAlign: TextAlign.center,
                                  style: TypeScale.body.copyWith(color: c.text2),
                                ),
                                if (_searchFailed || (_results == null && popular.hasError)) ...[
                                  const SizedBox(height: Space.l),
                                  YButton(
                                    label: 'Try again',
                                    kind: YButtonKind.secondary,
                                    onPressed: () {
                                      if (_results != null) {
                                        _onQuery(_query.text);
                                      } else {
                                        ref.invalidate(homeProvider);
                                      }
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(g, Space.xxl, g, 0),
                        sliver: SliverGrid(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: Space.xl, crossAxisSpacing: Space.l, childAspectRatio: 0.7),
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => _ArtistChoice(artist: list[i], picked: _picked.containsKey(list[i].id), onTap: () => _toggle(list[i])),
                            childCount: list.length,
                          ),
                        ),
                      ),
                    SliverToBoxAdapter(child: SizedBox(height: 120 + bottomInset)),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: g,
            right: g,
            bottom: bottomInset + Space.l,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 760 - g * 2),
                child: _ContinueBar(count: _picked.length, saving: _saving, onContinue: () => _finish(skip: false)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged, required this.searching});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool searching;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final r = BorderRadius.circular(Radii.card);
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: TypeScale.body.copyWith(color: c.text1),
      decoration: InputDecoration(
        hintText: 'Search artists',
        prefixIcon: Icon(YIcons.search, color: c.text2, size: 20),
        suffixIcon: searching
            ? Padding(
                padding: const EdgeInsets.all(14),
                child: SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: c.text2)),
              )
            : null,
        filled: true,
        fillColor: c.isDark ? c.surface2 : c.surface1,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(borderRadius: r, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: r, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: r,
          borderSide: BorderSide(color: c.accent, width: 2),
        ),
      ),
    );
  }
}

/// A round artist photo that, when picked, gains an accent ring and a check
/// badge that pops in with a little overshoot.
class _ArtistChoice extends StatelessWidget {
  const _ArtistChoice({required this.artist, required this.picked, required this.onTap});
  final ArtistSummary artist;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = context.reduceMotion ? Duration.zero : const Duration(milliseconds: 420);
    return Semantics(
      button: true,
      selected: picked,
      label: artist.name,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: LayoutBuilder(
            builder: (_, box) {
              final size = box.maxWidth.clamp(0.0, box.maxHeight - 52);
              return Column(
                children: [
                  AnimatedScale(
                    scale: picked ? 0.92 : 1,
                    duration: d,
                    curve: YCurves.spring,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _ArtistPhoto(artist: artist, size: size),
                        Positioned.fill(
                          child: AnimatedContainer(
                            duration: d,
                            curve: YCurves.glide,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: picked ? c.accent : c.accent.withValues(alpha: 0), width: 3),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 2,
                          bottom: 2,
                          child: AnimatedScale(
                            scale: picked ? 1 : 0,
                            duration: d,
                            curve: YCurves.spring,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: c.accent,
                                shape: BoxShape.circle,
                                border: Border.all(color: c.bg, width: 3),
                              ),
                              child: Icon(YIcons.check, size: 15, color: c.onAccent),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.s),
                  Text(
                    artist.name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TypeScale.callout.weight(650).copyWith(color: picked ? c.text1 : c.text2),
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

/// The accent button that slides up once something is picked. With nothing
/// picked, the Skip at the top is the way on.
class _ContinueBar extends StatelessWidget {
  const _ContinueBar({required this.count, required this.saving, required this.onContinue});
  final int count;
  final bool saving;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shown = count > 0;
    final d = context.reduceMotion ? Duration.zero : const Duration(milliseconds: 500);
    return IgnorePointer(
      ignoring: !shown,
      child: AnimatedSlide(
        offset: shown ? Offset.zero : const Offset(0, 1.6),
        duration: d,
        curve: YCurves.spring,
        child: AnimatedOpacity(
          opacity: shown ? 1 : 0,
          duration: d * 0.6,
          child: SizedBox(
            height: 56,
            child: Material(
              color: c.accent,
              borderRadius: BorderRadius.circular(Radii.control),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: saving ? null : onContinue,
                child: Center(
                  child: saving
                      ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: c.onAccent))
                      : (shown
                            ? Text(
                                'Continue with $count',
                                style: TypeScale.headline.copyWith(color: c.onAccent),
                              )
                            : null),
                ),
              ),
            ),
          ),
        ),
      ),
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
