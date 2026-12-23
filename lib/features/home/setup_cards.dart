import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/widgets/basics.dart';
import '../common/nav.dart';

/// One dismissible setup card at a time (spec 03 §4): Sync from day 2,
/// Android Auto from day 3 (Android), own music from day 5.
class SetupCards extends ConsumerStatefulWidget {
  const SetupCards({super.key});

  @override
  ConsumerState<SetupCards> createState() => _SetupCardsState();
}

class _SetupCardsState extends ConsumerState<SetupCards> {
  String? _card;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _pick();
  }

  Future<void> _pick() async {
    final s = ref.read(servicesProvider);
    var first = int.tryParse(await s.db.kvGet('first_run_at') ?? '');
    if (first == null) {
      first = DateTime.now().millisecondsSinceEpoch;
      await s.db.kvSet('first_run_at', '$first');
    }
    final days = (DateTime.now().millisecondsSinceEpoch - first) ~/ 86400000;
    final dismissed = (await s.db.kvGet('setup_cards_dismissed') ?? '').split(',').toSet();
    final candidates = [if (days >= 1 && !s.sync.status.enabled) 'sync', if (days >= 2 && Platform.isAndroid) 'car', if (days >= 4) 'local'].where((c) => !dismissed.contains(c));
    if (mounted) {
      setState(() {
        _card = candidates.firstOrNull;
        _loaded = true;
      });
    }
  }

  Future<void> _dismiss() async {
    final s = ref.read(servicesProvider);
    final dismissed = (await s.db.kvGet('setup_cards_dismissed') ?? '').split(',').where((e) => e.isNotEmpty).toSet()..add(_card!);
    await s.db.kvSet('setup_cards_dismissed', dismissed.join(','));
    if (mounted) setState(() => _card = null);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _card == null) return const SizedBox.shrink();
    final c = context.colors;
    final (icon, title, body, action, go) = switch (_card) {
      'sync' => (YIcons.devices, 'Use yfmp on all your devices', 'Keep your library the same everywhere and control playback from any device.', 'Set up sync', () => context.openSettings('sync')),
      'car' => (YIcons.radio, 'Use yfmp in your car', 'yfmp works with Android Auto. Turn it on once in Android Auto settings.', 'Show me how', () => context.openSettings('auto')),
      _ => (YIcons.localFile, 'Add your own music', 'Play files from your device next to everything else.', 'Add music', () => context.openSettings('library')),
    };
    return Gutter(
      child: Container(
        margin: const EdgeInsets.only(top: Space.s),
        padding: const EdgeInsets.all(Space.l),
        decoration: BoxDecoration(color: c.surface1, borderRadius: BorderRadius.circular(Radii.card)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: c.accentText),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TypeScale.bodyStrong.copyWith(color: c.text1)),
                  const SizedBox(height: Space.xs),
                  Text(body, style: TypeScale.subhead.copyWith(color: c.text2)),
                  const SizedBox(height: Space.m),
                  YButton(label: action, compact: true, kind: YButtonKind.secondary, onPressed: go),
                ],
              ),
            ),
            YIconButton(icon: YIcons.close, label: 'Dismiss', size: 18, color: c.text2, onPressed: _dismiss),
          ],
        ),
      ),
    );
  }
}
