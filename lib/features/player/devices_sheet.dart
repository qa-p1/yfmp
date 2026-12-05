import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../data/db/database.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/sync/connect/connect_service.dart';
import '../common/nav.dart';
import '../common/toast.dart';

IconData platformIcon(String p) => switch (p) {
  'android' || 'ios' => YIcons.phone,
  'macos' => YIcons.laptop,
  _ => YIcons.desktop,
};

Future<void> showDevicesSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: context.colors.surface1,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet))),
  builder: (_) => const SafeArea(child: DevicesPanel()),
);

/// Connect device list (spec 03 §9.8).
class DevicesPanel extends ConsumerWidget {
  const DevicesPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.watch(servicesProvider);
    final sync = ref.watch(syncStatusProvider).value;
    final devices = ref.watch(devicesProvider).value ?? const <RemoteDevice>[];
    final target = ref.watch(targetDeviceProvider).value;
    final local = ref.watch(playbackProvider).value;
    ref.watch(settingsTickProvider);
    final known = s.db.select(s.db.devices).get();
    if (sync == null || !sync.enabled) {
      return Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Play on your other devices', style: TypeScale.title2.copyWith(color: c.text1)),
            const SizedBox(height: Space.s),
            Text('Set up sync to see your other devices here, control them, and move playback between them.', style: TypeScale.body.copyWith(color: c.text2)),
            const SizedBox(height: Space.xl),
            YButton(
              label: 'Set up sync',
              onPressed: () {
                Navigator.pop(context);
                context.openSettings('sync');
              },
            ),
          ],
        ),
      );
    }
    Widget tile({required IconData icon, required String name, required String status, String? art, bool selected = false, VoidCallback? onTap, bool dim = false}) => Opacity(
      opacity: dim ? 0.5 : 1,
      child: ListTile(
        leading: Icon(icon, color: selected ? c.accentText : c.text1),
        title: Text(name, style: TypeScale.bodyStrong.copyWith(color: selected ? c.accentText : c.text1)),
        subtitle: Text(
          status,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TypeScale.subhead.copyWith(color: c.text2),
        ),
        trailing: art == null ? (selected ? Icon(YIcons.check, color: c.accentText) : null) : ArtworkImage(url: art, size: 40),
        onTap: onTap,
      ),
    );
    return ListView(
      shrinkWrap: true,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.l, 0, Space.l, Space.s),
          child: Text('Devices', style: TypeScale.title2.copyWith(color: c.text1)),
        ),
        tile(
          icon: platformIcon(Theme.of(context).platform.name),
          name: '${s.settings.get(Settings.deviceName)} (this device)',
          status: target == null ? (local?.playing ?? false ? 'Playing' : 'Idle') : 'Play here',
          selected: target == null,
          onTap: () {
            s.connect.setTarget(null);
            Navigator.pop(context);
          },
        ),
        for (final d in devices)
          tile(
            icon: platformIcon(d.platform),
            name: d.name,
            status: d.track == null ? 'Idle' : '${d.playing ? 'Playing' : 'Paused'} · ${d.track!['title']} · ${formatClock(d.position)}',
            art: d.track?['art'] as String?,
            selected: target == d.id,
            onTap: () async {
              Navigator.pop(context);
              if (local?.playing ?? false) {
                final ok = await s.connect.transferTo(d.id);
                showToast(ok ? 'Playing on ${d.name}' : "Couldn't reach ${d.name}.");
              } else {
                s.connect.setTarget(d.id);
              }
            },
          ),
        FutureBuilder<List<DeviceRow>>(
          future: known,
          builder: (context, snap) => Column(
            children: [
              for (final d in snap.data ?? const <DeviceRow>[])
                if (d.id != s.deviceId && !devices.any((x) => x.id == d.id) && !d.deleted)
                  tile(icon: platformIcon(d.platform), name: d.name, status: 'Last seen ${timeAgo(DateTime.fromMillisecondsSinceEpoch(d.lastSeenAt))}', dim: true),
            ],
          ),
        ),
        const SizedBox(height: Space.l),
      ],
    );
  }
}
