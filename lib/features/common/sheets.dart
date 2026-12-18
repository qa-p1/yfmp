import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design/icons.dart';
import '../../core/design/springs.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/widgets/basics.dart';

/// How sheets travel: they glide up quickly and settle, and drop away
/// faster than they came.
const sheetMotion = AnimationStyle(duration: Duration(milliseconds: 420), reverseDuration: Duration(milliseconds: 240), curve: YCurves.glide, reverseCurve: Curves.easeInCubic);

/// A bottom sheet in the new look: rounded top, a short grab handle, and
/// never taller than most of the screen.
Future<T?> showYSheet<T>(BuildContext context, {required WidgetBuilder builder, double maxHeight = 0.86}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  sheetAnimationStyle: context.reduceMotion ? AnimationStyle.noAnimation : sheetMotion,
  builder: (ctx) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * maxHeight),
      child: Builder(builder: builder),
    ),
  ),
);

/// One row in a sheet: an icon, a label, and red for things that remove.
class SheetRow extends StatelessWidget {
  const SheetRow({required this.icon, required this.label, required this.onTap, this.danger = false, this.trailing, super.key});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = danger ? c.danger : c.text1;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.l),
          child: Row(
            children: [
              Icon(icon, size: 22, color: fg),
              const SizedBox(width: Space.l),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.body.copyWith(color: fg, fontWeight: FontWeight.w600),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// A centred card that eases in from slightly small, for questions that
/// need an answer: a title, a line of context, optional content and two
/// buttons side by side.
Future<T?> showYDialog<T>(BuildContext context, {required WidgetBuilder builder}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: true,
  barrierLabel: 'Close',
  barrierColor: const Color(0x99000000),
  transitionDuration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 320),
  pageBuilder: (ctx, _, _) => SafeArea(child: Builder(builder: builder)),
  transitionBuilder: (_, a, _, child) {
    final curved = CurvedAnimation(parent: a, curve: YCurves.spring, reverseCurve: Curves.easeInCubic);
    return FadeTransition(
      opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
      child: ScaleTransition(scale: Tween<double>(begin: 0.92, end: 1).animate(curved), child: child),
    );
  },
);

/// The card [showYDialog] shows.
class YDialog extends StatelessWidget {
  const YDialog({required this.title, required this.actions, this.message, this.content, super.key});
  final String title;
  final String? message;
  final Widget? content;

  /// Usually a secondary Cancel and the main action, side by side.
  final List<Widget> actions;
  // Listed cancel first; with three or more the list is shown bottom-up.

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.xl),
            child: Material(
              color: c.surface1,
              borderRadius: BorderRadius.circular(28),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.l),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: TypeScale.title2.copyWith(color: c.text1, fontWeight: FontWeight.w800, height: 1.2),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: Space.s),
                      Text(message!, style: TypeScale.body.copyWith(color: c.text2)),
                    ],
                    if (content != null) ...[const SizedBox(height: Space.l), content!],
                    const SizedBox(height: Space.xl),
                    // Two answers sit side by side; three or more stack, main one first.
                    if (actions.length <= 2)
                      Row(
                        children: [
                          for (final (i, a) in actions.indexed) ...[
                            if (i > 0) const SizedBox(width: Space.s),
                            Expanded(child: a),
                          ],
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, a) in actions.reversed.indexed) ...[
                            if (i > 0) const SizedBox(height: Space.s),
                            a,
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A list of choices in a sheet, with a check that springs onto the
/// current one. Returns the picked value, or null if dismissed.
Future<T?> pickOne<T>(BuildContext context, {required String title, required T value, required Map<T, String> options}) => showYSheet<T>(
  context,
  builder: (ctx) {
    final c = ctx.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.m),
          child: Text(
            title,
            style: TypeScale.title2.copyWith(color: c.text1, fontWeight: FontWeight.w800),
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            child: SettingsGroup(
              children: [
                for (final e in options.entries) ChoiceRow(label: e.value, selected: e.key == value, onTap: () => Navigator.pop(ctx, e.key)),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.m),
      ],
    );
  },
);

/// One choice: its label, and an accent check when it is the current one.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({required this.label, required this.selected, required this.onTap, super.key});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.l),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TypeScale.body.copyWith(color: c.text1, fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
                  ),
                ),
                AnimatedScale(
                  scale: selected ? 1 : 0,
                  duration: const Duration(milliseconds: 360),
                  curve: selected ? YCurves.spring : Curves.easeIn,
                  child: Icon(YIcons.check, size: 20, color: c.accent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
