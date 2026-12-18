import 'package:material_ui/material_ui.dart';

import '../../core/design/icons.dart';
import '../../core/design/tokens.dart';

/// Shown in the full player when a song can't play: the reason in plain
/// words, then Retry and Skip.
class PlayErrorBar extends StatelessWidget {
  const PlayErrorBar({required this.message, required this.color, required this.onRetry, required this.onSkip, super.key});
  final String message;

  /// Text colour on the player's tinted background.
  final Color color;
  final VoidCallback onRetry;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    Widget pill(String label, VoidCallback onTap, {bool strong = false}) => Material(
      color: color.withValues(alpha: strong ? 0.22 : 0.10),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.l),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: TypeScale.callout.copyWith(color: color, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.s),
        child: Row(
          children: [
            Icon(YIcons.info, size: 18, color: color.withValues(alpha: 0.8)),
            const SizedBox(width: Space.s),
            Expanded(
              child: Text(message, maxLines: 3, style: TypeScale.subhead.copyWith(color: color.withValues(alpha: 0.9))),
            ),
            const SizedBox(width: Space.s),
            pill('Retry', onRetry, strong: true),
            const SizedBox(width: Space.xs),
            pill('Skip', onSkip),
          ],
        ),
      ),
    );
  }
}
