import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/services.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/sync/sync_engine.dart';
import '../common/art_glow.dart';
import '../common/nav.dart';
import '../player/devices_sheet.dart';

/// One line describing sync for headers and settings (spec 07 §6).
String syncStatusText(SyncStatus s) => switch (s.phase) {
  SyncPhase.off => 'Sync is off',
  SyncPhase.idle => s.lastSyncAt == null ? 'Synced' : 'Synced ${timeAgo(s.lastSyncAt!)}',
  SyncPhase.syncing => 'Syncing…',
  SyncPhase.offline => 'Offline. Changes will sync when you’re back online.',
  SyncPhase.paused => 'Sync paused',
  SyncPhase.auth => 'Sign in again to keep syncing',
  SyncPhase.schemaOld => 'Update the database to keep syncing',
  SyncPhase.limit => 'Your Supabase project is over its free limits',
};

/// You (spec 03 §8): this device, listening this week, and the way into
/// insights, downloads, history and settings.
class YouPage extends ConsumerWidget {
  const YouPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    ref.watch(settingsTickProvider);
    final sync = ref.watch(syncStatusProvider).value ?? const SyncStatus(SyncPhase.off);
    final minutes = ref.watch(weekMinutesProvider).value;
    final update = ref.watch(updateProvider).value;
    final downloads = ref.watch(downloadsProvider).value ?? const [];
    final active = downloads.where((d) => d.state == 'queued' || d.state == 'running').length;
    final name = s.settings.get(Settings.deviceName).isEmpty ? 'This device' : s.settings.get(Settings.deviceName);
    final syncBad = const {SyncPhase.auth, SyncPhase.schemaOld, SyncPhase.limit}.contains(sync.phase);

    final g = Layout.gutter(MediaQuery.sizeOf(context).width);
    Widget row(IconData icon, String title, String? sub, VoidCallback onTap) => ListTile(
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(color: c.text1.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(9)),
        child: Icon(icon, size: 18, color: c.text1),
      ),
      title: Text(title, style: TypeScale.bodyStrong.copyWith(color: c.text1)),
      subtitle: sub == null ? null : Text(sub, style: TypeScale.subhead.copyWith(color: c.text2)),
      trailing: Icon(YIcons.chevronRight, color: c.text2, size: 18),
      onTap: onTap,
    );

    return LargeTitlePage(
      background: const ArtGlow(),
      title: 'You',
      actions: [YIconButton(icon: YIcons.settings, label: 'Settings', onPressed: () => context.openSettings())],
      slivers: [
        SliverToBoxAdapter(
          child: Gutter(
            child: YouCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: c.text1,
                    child: Icon(platformIcon(platformName()), color: c.bg),
                  ),
                  const SizedBox(width: Space.l),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TypeScale.headline.copyWith(color: c.text1, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(sync.enabled ? YIcons.sync : YIcons.offline, size: 14, color: syncBad ? c.danger : c.text2),
                            const SizedBox(width: Space.xs),
                            Flexible(
                              child: Text(
                                sync.email != null && sync.phase == SyncPhase.idle ? '${sync.email} · ${syncStatusText(sync)}' : syncStatusText(sync),
                                maxLines: 2,
                                style: TypeScale.subhead.copyWith(color: syncBad ? c.danger : c.text2),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!sync.enabled) YButton(label: 'Set up sync', compact: true, kind: YButtonKind.secondary, onPressed: () => context.openSettings('sync')),
                  if (sync.enabled) YIconButton(icon: YIcons.devices, label: 'Devices', onPressed: () => showDevicesSheet(context)),
                ],
              ),
            ),
          ),
        ),
        if (update != null)
          SliverToBoxAdapter(
            child: Gutter(
              child: Padding(
                padding: const EdgeInsets.only(top: Space.m),
                child: YouCard(
                  color: c.accent.withValues(alpha: 0.18),
                  child: Row(
                    children: [
                      Icon(YIcons.download, color: c.accentText),
                      const SizedBox(width: Space.m),
                      Expanded(
                        child: Text('YFMP ${update.version} is available', style: TypeScale.bodyStrong.copyWith(color: c.text1)),
                      ),
                      YButton(
                        label: 'Get it',
                        compact: true,
                        onPressed: () => launchUrl(Uri.parse(update.pageUrl), mode: LaunchMode.externalApplication),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Gutter(
            child: Padding(
              padding: const EdgeInsets.only(top: Space.m),
              child: YouCard(
                onTap: () => context.goPath('/you/insights'),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'This week',
                            style: TypeScale.footnote.copyWith(color: c.text2, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: Space.xs),
                          Text(
                            minutes == null ? '—' : '$minutes',
                            style: TypeScale.largeTitle.copyWith(
                              color: c.text1,
                              fontSize: 52,
                              fontWeight: FontWeight.w800,
                              height: 1,
                              letterSpacing: -1.6,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          Text(minutes == 1 ? 'minute of listening' : 'minutes of listening', style: TypeScale.subhead.copyWith(color: c.text2)),
                        ],
                      ),
                    ),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: c.text1, shape: BoxShape.circle),
                      child: Icon(YIcons.insights, color: c.bg, size: 22),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: g - Space.m, vertical: Space.l),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                SettingsGroup(
                  children: [
                    row(YIcons.insights, 'Insights', 'Your top songs, artists and listening habits', () => context.goPath('/you/insights')),
                    row(YIcons.download, 'Downloads', active > 0 ? 'Downloading $active' : '${downloads.where((d) => d.state == 'done').length} downloaded', () => context.goPath('/you/downloads')),
                    row(YIcons.history, 'History', 'Everything you’ve played', () => context.goPath('/you/history')),
                  ],
                ),
                const SizedBox(height: Space.s),
                SettingsGroup(
                  children: [
                    row(YIcons.settings, 'Settings', null, () => context.openSettings()),
                    row(YIcons.info, 'About YFMP', 'Version ${s.version}', () => context.goPath('/you/about')),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: Layout.scrollEnd)),
      ],
    );
  }
}

/// A rounded card in the new look: soft white fill on the dark base.
class YouCard extends StatelessWidget {
  const YouCard({required this.child, this.color, this.onTap, super.key});
  final Widget child;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color ?? context.colors.text1.withValues(alpha: 0.07),
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(Space.l), child: child),
    ),
  );
}
