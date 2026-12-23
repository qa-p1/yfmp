import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../engine/models.dart';
import '../features/detail/album_screen.dart';
import '../features/detail/artist_screen.dart';
import '../features/detail/mix_screen.dart';
import '../features/detail/mood_screen.dart';
import '../features/detail/playlist_screen.dart';
import '../features/detail/remote_playlist_screen.dart';
import '../features/detail/smart_list_screen.dart';
import '../features/home/home_page.dart';
import '../features/library/library_page.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/player/full_player.dart';
import '../features/search/chart_screen.dart';
import '../features/search/search_page.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/sync_setup_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/you/about_screen.dart';
import '../features/you/downloads_screen.dart';
import '../features/you/history_screen.dart';
import '../features/you/insights_screen.dart';
import '../features/you/you_page.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

String _id(GoRouterState s) => Uri.decodeComponent(s.pathParameters['id']!);

/// Detail routes every tab can push, so each tab keeps its own history.
List<RouteBase> _details() => [
  GoRoute(
    path: 'album/:id',
    builder: (_, s) => AlbumScreen(id: _id(s)),
  ),
  GoRoute(
    path: 'artist/:id',
    builder: (_, s) => ArtistScreen(id: _id(s)),
  ),
  GoRoute(
    path: 'playlist/:id',
    builder: (_, s) => PlaylistScreen(id: _id(s)),
  ),
  GoRoute(
    path: 'ytplaylist/:id',
    builder: (_, s) => RemotePlaylistScreen(id: _id(s)),
  ),
  GoRoute(
    path: 'mix/:id',
    builder: (_, s) => MixScreen(id: _id(s)),
  ),
  GoRoute(
    path: 'smart/:id',
    builder: (_, s) => SmartListScreen(id: _id(s)),
  ),
  GoRoute(
    path: 'chart/:id',
    builder: (_, s) => ChartScreen(id: _id(s)),
  ),
  GoRoute(
    path: 'mood',
    redirect: (_, s) => s.extra is MoodCategory ? null : '/${s.uri.pathSegments.first}',
    builder: (_, s) => MoodScreen(mood: s.extra! as MoodCategory),
  ),
];

/// Pages that slide over the shell from the side on desktop and from the
/// bottom on phones.
Page<void> _playerPage(GoRouterState s) {
  final view = PlayerView.values.asNameMap()[s.uri.queryParameters['view']] ?? PlayerView.nowPlaying;
  return CustomTransitionPage<void>(
    key: s.pageKey,
    child: FullPlayerPage(initial: view),
    transitionDuration: const Duration(milliseconds: 420),
    transitionsBuilder: (context, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: const Cubic(0.05, 0.7, 0.1, 1), reverseCurve: const Cubic(0.3, 0, 1, 1));
      if (MediaQuery.of(context).disableAnimations) return FadeTransition(opacity: anim, child: child);
      return SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(curved),
        child: child,
      );
    },
  );
}

GoRouter buildRouter({required bool onboarded}) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: onboarded ? '/home' : '/onboarding',
  redirect: (_, s) {
    final seg = s.uri.pathSegments;
    // Deep links without a tab (yfmp://album/ID → /album/ID) open in Home.
    if (seg.length == 2 && const {'album', 'artist', 'playlist', 'ytplaylist', 'mix', 'smart'}.contains(seg.first)) {
      return '/home/${seg.first}/${seg[1]}';
    }
    if (seg.isEmpty) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
    GoRoute(path: '/player', parentNavigatorKey: rootNavigatorKey, pageBuilder: (_, s) => _playerPage(s)),
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/home', builder: (_, _) => const HomePage(), routes: _details())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/search', builder: (_, _) => const SearchPage(), routes: _details())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/library', builder: (_, _) => const LibraryPage(), routes: _details())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/you',
              builder: (_, _) => const YouPage(),
              routes: [
                ..._details(),
                GoRoute(path: 'insights', builder: (_, _) => const InsightsScreen()),
                GoRoute(path: 'downloads', builder: (_, _) => const DownloadsScreen()),
                GoRoute(path: 'history', builder: (_, _) => const HistoryScreen()),
                GoRoute(path: 'about', builder: (_, _) => const AboutScreen()),
                GoRoute(
                  path: 'sync-setup',
                  builder: (_, s) => SyncSetupScreen(pairPayload: s.extra is String ? s.extra! as String : null),
                ),
                GoRoute(
                  path: 'settings',
                  builder: (_, _) => const SettingsScreen(),
                  routes: [
                    GoRoute(
                      path: ':section',
                      builder: (_, s) => SettingsScreen(section: s.pathParameters['section']),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
