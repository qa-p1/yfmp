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
  // On phones the shell Scaffold already floats snackbars above the tab bar
  // and safe area; only the floating mini player needs clearing.
  final phone = w < Layout.compactMax;
  final side = phone ? 16.0 : ((w - 440) / 2).clamp(16.0, double.infinity);
  final bottom = phone ? Layout.scrollEnd - Space.x3 + Space.s : (w >= Layout.expandedMin ? Layout.playerBarHeight + 16 : Layout.miniPlayerHeight + 24);
  m
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: TypeScale.callout.copyWith(color: c.text1)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.surface3,
        elevation: 8,
        duration: onUndo == null ? duration : const Duration(seconds: 5),
        // Phones: full width above the mini player. Larger windows: a
        // compact pill centred above the player instead of a page-wide bar.
        margin: EdgeInsets.fromLTRB(side, 0, side, bottom + (phone ? 0 : MediaQuery.paddingOf(ctx).bottom)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.control)),
        action: onUndo == null ? null : SnackBarAction(label: undoLabel, textColor: c.accentText, onPressed: onUndo),
      ),
    );
}

/// Shows the catalogue message for a failure code (or the raw text).
void showFailure(String codeOrMessage) => showToast(failureMessageFor(codeOrMessage));
