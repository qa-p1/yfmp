import 'package:material_ui/material_ui.dart';

import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();

/// Bottom toast above the mini player, 4 s, optional Undo; one at a time
/// (spec 02 §8 `Toast`).
void showToast(String message, {VoidCallback? onUndo, String undoLabel = 'Undo', Duration duration = const Duration(seconds: 4)}) {
  final m = messengerKey.currentState;
  if (m == null) return;
  final ctx = m.context;
  final c = ctx.colors;
  final w = MediaQuery.sizeOf(ctx).width;
  final bottom = w < Layout.compactMax ? Layout.tabBarHeight + Layout.miniPlayerHeight + 24 : (w >= Layout.expandedMin ? Layout.playerBarHeight + 16 : Layout.miniPlayerHeight + 24);
  m
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: TypeScale.callout.copyWith(color: c.text1)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.surface3,
        duration: onUndo == null ? duration : const Duration(seconds: 5),
        margin: EdgeInsets.fromLTRB(16, 0, 16, bottom + MediaQuery.paddingOf(ctx).bottom),
        width: w >= Layout.compactMax ? null : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.control)),
        action: onUndo == null ? null : SnackBarAction(label: undoLabel, textColor: c.accentText, onPressed: onUndo),
      ),
    );
}

/// Shows the catalogue message for a failure code (or the raw text).
void showFailure(String codeOrMessage) => showToast(failureMessageFor(codeOrMessage));
