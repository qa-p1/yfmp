import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'app/services.dart';
import 'core/design/colors.dart';
import 'core/design/theme.dart';
import 'core/design/tokens.dart';
import 'core/logging/log.dart';
import 'engine/platform/desktop/desktop_integration.dart';

void main(List<String> args) {
  // Everything runs inside one zone so uncaught errors reach the log and
  // the binding isn't created in a different zone than runApp.
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (d) {
      Log.e('flutter', d.exceptionAsString(), d.exception, d.stack);
      FlutterError.presentError(d);
    };
    // Bundled fonts aren't packages, so their licences are registered here.
    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks(['Bricolage Grotesque'], await rootBundle.loadString('assets/licenses/BricolageGrotesque-OFL.txt'));
      yield LicenseEntryWithLineBreaks(['Phosphor Icons'], await rootBundle.loadString('assets/licenses/Phosphor-MIT.txt'));
    });
    if (isDesktop) await DesktopIntegration.prepareWindow(hidden: args.contains('--minimized'));

    final AppServices services;
    final bool onboarded;
    try {
      services = await AppServices.boot();
      onboarded = await services.db.kvGet('onboarded') != null;
    } on Object catch (e, st) {
      Log.e('boot', 'startup failed', e, st);
      runApp(BootFailure(error: e));
      return;
    }
    runApp(
      ProviderScope(
        retry: providerRetry,
        overrides: [servicesProvider.overrideWithValue(services)],
        child: YfmpApp(onboarded: onboarded),
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(services.afterFirstFrame()));
  }, (e, st) => Log.e('zone', 'uncaught', e, st));
}

/// Shown instead of a blank window when startup fails (e.g. the database
/// can't be opened), with the log location for a bug report.
class BootFailure extends StatelessWidget {
  const BootFailure({required this.error, super.key});
  final Object error;

  @override
  Widget build(BuildContext context) {
    final c = YColors.dark(AccentChoice.byName(null));
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(c),
      home: Scaffold(
        backgroundColor: c.bg,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'yfmp couldn’t start',
                    style: TypeScale.title1.copyWith(color: c.text1),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Something went wrong while opening your library. Restart yfmp; if this keeps happening, report it with the log file below.',
                    style: TypeScale.body.copyWith(color: c.text2),
                  ),
                  const SizedBox(height: 16),
                  SelectableText(
                    '$error',
                    style: TextStyle(color: c.text2, fontSize: 12, fontFamily: 'monospace'),
                  ),
                  if (Log.filePath != null) ...[const SizedBox(height: 12), SelectableText('Log: ${Log.filePath}', style: TypeScale.footnote.copyWith(color: c.text3))],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
