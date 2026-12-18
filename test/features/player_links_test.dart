import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/features/common/nav.dart';

/// A tab shell like the app's, with a player page that slides over it.
GoRouter _router(Map<String, BuildContext> ctx) {
  Widget page(String name) => Builder(
    builder: (c) {
      ctx[name] = c;
      return Text(name, textDirection: TextDirection.ltr);
    },
  );
  final root = GlobalKey<NavigatorState>();
  List<RouteBase> details() => [GoRoute(path: 'artist/:id', builder: (_, s) => page('artist ${s.pathParameters['id']}'))];
  return GoRouter(
    navigatorKey: root,
    initialLocation: '/library',
    routes: [
      GoRoute(path: '/player', parentNavigatorKey: root, builder: (_, _) => page('player')),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => shell,
        branches: [
          for (final tab in tabBranches)
            StatefulShellBranch(
              routes: [GoRoute(path: '/$tab', builder: (_, _) => page(tab), routes: details())],
            ),
        ],
      ),
    ],
  );
}

void main() {
  testWidgets('a name tapped in the player opens on the tab under it, not Home', (t) async {
    final ctx = <String, BuildContext>{};
    final r = _router(ctx);
    await t.pumpWidget(MaterialApp.router(routerConfig: r));
    ctx['library']!.openPlayer();
    await t.pumpAndSettle();
    ctx['player']!.openArtist('yt:UC1');
    await t.pumpAndSettle();
    expect(r.routerDelegate.currentConfiguration.last.matchedLocation, '/library/artist/yt%3AUC1');
    expect(find.text('artist yt:UC1'), findsOneWidget);
    expect(find.text('player'), findsNothing);
  });

  testWidgets('the player opens once, however often it is asked', (t) async {
    final ctx = <String, BuildContext>{};
    final r = _router(ctx);
    await t.pumpWidget(MaterialApp.router(routerConfig: r));
    ctx['library']!.openPlayer();
    await t.pumpAndSettle();
    ctx['library']!.openPlayer();
    await t.pumpAndSettle();
    expect(r.routerDelegate.currentConfiguration.matches.whereType<ImperativeRouteMatch>(), hasLength(1));
  });

  testWidgets('a player that finishes closing late never pops the page a link opened', (t) async {
    final ctx = <String, BuildContext>{};
    final r = _router(ctx);
    await t.pumpWidget(MaterialApp.router(routerConfig: r));
    ctx['library']!.openPlayer();
    await t.pumpAndSettle();
    final player = ctx['player']!;
    // A link in the player closes it and opens the artist…
    player.openArtist('yt:UC1');
    await t.pump();
    // …then the pull-down spring ends and the player asks to close again.
    player.popIfCurrent();
    await t.pumpAndSettle();
    expect(find.text('artist yt:UC1'), findsOneWidget);
    expect(r.routerDelegate.currentConfiguration.last.matchedLocation, '/library/artist/yt%3AUC1');
  });
}
