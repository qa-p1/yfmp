import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/design/springs.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';
import '../../core/widgets/pressable.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();

/// One message on screen.
class ToastData {
  ToastData(this.message, {this.onUndo, this.undoLabel = 'Undo', this.duration = const Duration(seconds: 4)}) : id = _next++;
  static int _next = 0;
  final int id;
  final String message;
  final VoidCallback? onUndo;
  final String undoLabel;
  final Duration duration;
}

/// The message showing now, if any. [ToastLayer] draws it.
final toastNotifier = ValueNotifier<ToastData?>(null);

/// A short message in a floating pill above the tab bar and mini player.
/// One at a time: a new one replaces the old. With [onUndo] it gets an
/// Undo button and stays a little longer.
void showToast(String message, {VoidCallback? onUndo, String undoLabel = 'Undo', Duration duration = const Duration(seconds: 4)}) {
  toastNotifier.value = ToastData(message, onUndo: onUndo, undoLabel: undoLabel, duration: onUndo == null ? duration : const Duration(seconds: 5));
}

/// Shows the catalogue message for a failure code (or the raw text).
void showFailure(String codeOrMessage) => showToast(failureMessageFor(codeOrMessage));

/// Draws [toastNotifier]'s message [bottom] pixels above the screen edge.
/// It springs up into place, can be swiped down to dismiss, and drops
/// away when its time is up. Place it over the app in a Stack.
class ToastLayer extends StatefulWidget {
  const ToastLayer({required this.bottom, super.key});
  final double bottom;

  @override
  State<ToastLayer> createState() => _ToastLayerState();
}

class _ToastLayerState extends State<ToastLayer> with SingleTickerProviderStateMixin {
  late final _c = AnimationController.unbounded(vsync: this);
  ToastData? _shown;
  Timer? _timer;
  double _drag = 0;

  bool get _reduce => context.reduceMotion;

  @override
  void initState() {
    super.initState();
    toastNotifier.addListener(_onToast);
  }

  @override
  void dispose() {
    toastNotifier.removeListener(_onToast);
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  void _onToast() {
    final t = toastNotifier.value;
    if (t == null) return;
    _timer?.cancel();
    setState(() {
      _shown = t;
      _drag = 0;
    });
    // A replacement pops from slightly lower so the change reads.
    if (_c.value > 0.5) _c.value = 0.55;
    unawaited(_c.springTo(1, spring: YSprings.lively, reduceMotion: _reduce));
    _timer = Timer(t.duration, _hide);
  }

  Future<void> _hide() async {
    _timer?.cancel();
    final id = _shown?.id;
    if (_reduce) {
      _c.value = 0;
    } else {
      await _c.animateTo(0, duration: const Duration(milliseconds: 200), curve: Curves.easeInCubic);
    }
    if (!mounted || _shown?.id != id) return;
    setState(() => _shown = null);
    if (toastNotifier.value?.id == id) toastNotifier.value = null;
  }

  @override
  Widget build(BuildContext context) {
    final t = _shown;
    if (t == null) return const SizedBox.shrink();
    final c = context.colors;
    final w = MediaQuery.sizeOf(context).width;
    final side = w < Layout.compactMax ? Space.l : ((w - 440) / 2).clamp(Space.l, double.infinity);
    final pill = Material(
      color: c.isDark ? c.surface3 : c.text1,
      elevation: 0,
      shape: const StadiumBorder(),
      child: Padding(
        padding: EdgeInsets.fromLTRB(Space.xl, Space.xs, t.onUndo == null ? Space.xl : Space.xs, Space.xs),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  t.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.callout.copyWith(color: c.isDark ? c.text1 : c.bg, fontWeight: FontWeight.w600),
                ),
              ),
              if (t.onUndo != null)
                Pressable(
                  haptic: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      t.onUndo!();
                      unawaited(_hide());
                    },
                    child: Container(
                      height: 36,
                      margin: const EdgeInsets.only(left: Space.s),
                      padding: const EdgeInsets.symmetric(horizontal: Space.l),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: c.isDark ? c.text1 : c.bg, borderRadius: BorderRadius.circular(Radii.pill)),
                      child: Text(
                        t.undoLabel,
                        style: TypeScale.callout.copyWith(color: c.isDark ? c.bg : c.text1, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return Positioned(
      left: side,
      right: side,
      bottom: widget.bottom,
      child: GestureDetector(
        onVerticalDragUpdate: (d) => setState(() => _drag = (_drag + d.delta.dy).clamp(-8, 200)),
        onVerticalDragEnd: (d) {
          if (_drag > 28 || (d.primaryVelocity ?? 0) > 400) {
            unawaited(_hide());
          } else {
            setState(() => _drag = 0);
          }
        },
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, child) {
            final v = _c.value;
            return Opacity(
              opacity: v.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, 36 * (1 - v) + _drag),
                child: Transform.scale(scale: 0.92 + 0.08 * v, child: child),
              ),
            );
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Radii.pill),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: c.isDark ? 0.5 : 0.18),
                  blurRadius: 24,
                  spreadRadius: -6,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Semantics(liveRegion: true, child: pill),
          ),
        ),
      ),
    );
  }
}
