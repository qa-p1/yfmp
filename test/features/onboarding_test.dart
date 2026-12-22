import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/app/providers.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/engine/models.dart';
import 'package:yfmp/features/common/art_glow.dart';
import 'package:yfmp/features/onboarding/onboarding_screen.dart';

class _FakeActions implements OnboardingActions {
  final searches = <String>[];
  List<ArtistSummary>? finished;

  @override
  Future<List<ArtistSummary>> searchArtists(String query) async {
    searches.add(query);
    return const [ArtistSummary(id: 'yt:s1', name: 'Search Hit', thumbnailUrl: '')];
  }

  @override
  Future<void> finish(List<ArtistSummary> picks) async => finished = picks;
}

const _popular = [
  ArtistSummary(id: 'yt:a', name: 'Arijit Singh', thumbnailUrl: ''),
  ArtistSummary(id: 'yt:b', name: 'Billie Eilish', thumbnailUrl: ''),
  ArtistSummary(id: 'yt:c', name: 'Coldplay', thumbnailUrl: ''),
];

Future<_FakeActions> _pump(WidgetTester tester, {AsyncValue<List<ArtistSummary>> popular = const AsyncData(_popular)}) async {
  final actions = _FakeActions();
  final router = GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/home', builder: (_, _) => const Text('HOME')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingActionsProvider.overrideWithValue(actions),
        onboardingArtistsProvider.overrideWithValue(popular),
        // The page glow follows the playing song; nothing plays here.
        glowColorsProvider.overrideWithValue(null),
        playbackProvider.overrideWith((ref) => const Stream.empty()),
      ],
      child: MaterialApp.router(theme: buildTheme(YColors.dark(AccentChoice.values.first)), routerConfig: router),
    ),
  );
  await tester.pump();
  return actions;
}

/// The page glow drifts forever, so pumpAndSettle never settles.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}

void main() {
  testWidgets('opens straight on the artist picker: no welcome or "You’re in" screen', (tester) async {
    await _pump(tester);
    expect(find.text('Pick a few artists'), findsOneWidget);
    expect(find.text('Get started'), findsNothing);
    expect(find.text('Your music, everywhere you are.'), findsNothing);
    expect(find.text('Arijit Singh'), findsOneWidget);
    expect(find.bySemanticsLabel('Skip'), findsWidgets);
  });

  testWidgets('Skip finishes with no picks and lands on Home', (tester) async {
    final actions = await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('onboarding-skip')));
    await _settle(tester);
    expect(actions.finished, isEmpty);
    expect(find.text('HOME'), findsOneWidget);
    expect(find.text('You’re in'), findsNothing);
  });

  testWidgets('picking artists and continuing saves them and goes Home', (tester) async {
    final actions = await _pump(tester);
    await tester.tap(find.text('Billie Eilish'));
    await tester.tap(find.text('Coldplay'));
    await _settle(tester);
    expect(find.text('Continue with 2'), findsOneWidget);
    await tester.tap(find.text('Continue with 2'));
    await _settle(tester);
    expect(actions.finished!.map((a) => a.name), ['Billie Eilish', 'Coldplay']);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('tapping a picked artist again unpicks it', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Coldplay'));
    await _settle(tester);
    expect(find.text('Continue with 1'), findsOneWidget);
    await tester.tap(find.text('Coldplay'));
    await _settle(tester);
    expect(find.text('Continue with 1'), findsNothing);
  });

  testWidgets('search shows matching artists after a pause', (tester) async {
    final actions = await _pump(tester);
    await tester.enterText(find.byType(TextField), 'search');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(actions.searches, ['search']);
    expect(find.text('Search Hit'), findsOneWidget);
    expect(find.text('Arijit Singh'), findsNothing);
  });

  testWidgets('says so while popular artists are loading', (tester) async {
    await _pump(tester, popular: const AsyncLoading());
    expect(find.text('Finding popular artists…'), findsOneWidget);
    // Skip still works while loading.
    expect(find.byKey(const ValueKey('onboarding-skip')), findsOneWidget);
  });
}
