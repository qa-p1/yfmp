import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalCupertinoLocalizations, GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/colors.dart';
import '../core/design/theme.dart';
import '../core/logging/log.dart';
import '../core/utils/links.dart';
import '../data/repositories/settings_repository.dart';
import '../features/common/open_link.dart';
import '../features/common/toast.dart';
import '../features/shell/app_shell.dart' show ToastHost;
import '../l10n/app_localizations.dart';
import '../router/router.dart';
import 'providers.dart';

class YfmpApp extends ConsumerStatefulWidget {
  const YfmpApp({required this.onboarded, super.key});
  final bool onboarded;

  @override
  ConsumerState<YfmpApp> createState() => _YfmpAppState();
}

class _YfmpAppState extends ConsumerState<YfmpApp> {
  late final GoRouter _router = buildRouter(onboarded: widget.onboarded);
  StreamSubscription<String>? _toasts;
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    final s = ref.read(servicesProvider);
    _toasts = s.toasts.stream.listen(showFailure);
    unawaited(_listenLinks());
  }

  Future<void> _listenLinks() async {
    try {
      final links = AppLinks();
      _links = links.uriLinkStream.listen(_handle);
    } on Object catch (e) {
      // Not supported on every desktop build; deep links are optional there.
      Log.w('app', 'deep links unavailable', e);
    }
  }

  void _handle(Uri uri) {
    final target = parseLink(uri.toString());
    final ctx = rootNavigatorKey.currentContext;
    if (target == null || ctx == null) return;
    unawaited(openLink(ctx, ref, target));
  }

  @override
  void dispose() {
    unawaited(_toasts?.cancel());
    unawaited(_links?.cancel());
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(settingsTickProvider);
    final settings = ref.read(servicesProvider).settings;
    final accent = AccentChoice.byName(settings.get(Settings.accent));
    final mode = switch (settings.get(Settings.themeMode)) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
    final motion = settings.get(Settings.reduceMotion);
    return MaterialApp.router(
      title: 'YFMP',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(YColors.light(accent)),
      darkTheme: buildTheme(YColors.dark(accent)),
      themeMode: mode,
      routerConfig: _router,
      scaffoldMessengerKey: messengerKey,
      localizationsDelegates: const [L10n.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      supportedLocales: L10n.supportedLocales,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final reduce = switch (motion) {
          'on' => true,
          'off' => false,
          _ => mq.disableAnimations,
        };
        return MediaQuery(
          data: mq.copyWith(disableAnimations: reduce),
          child: ToastHost(child: child!),
        );
      },
    );
  }
}
