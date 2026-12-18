import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/services.dart';
import '../../core/design/colors.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/basics.dart';
import '../../data/db/database.dart' show DownloadRow;
import '../../data/repositories/settings_repository.dart';
import '../../engine/downloads/download_tools.dart';
import '../../engine/models.dart';
import '../../engine/platform/desktop/autostart.dart';
import '../../engine/platform/desktop/desktop_integration.dart' show isDesktop;
import '../../engine/sync/sync_engine.dart';
import '../../engine/youtube/regions.dart';
import '../common/menus.dart';
import '../common/toast.dart';
import '../player/devices_sheet.dart';
import '../you/you_page.dart';
import 'sync_setup_screen.dart';

/// The 13 sections from spec 03 §11, in order. Platform-only sections hide
/// where they don't apply.
enum SettingsSection {
  playback('Playback', YIcons.play),
  quality('Audio quality', YIcons.waveform),
  downloads('Downloads', YIcons.download),
  storage('Storage & backup', YIcons.folderAdd),
  appearance('Appearance', YIcons.textSize),
  home('Home', YIcons.home),
  sync('Sync & devices', YIcons.sync),
  library('Library', YIcons.library),
  auto('Android Auto', YIcons.radio),
  desktop('Desktop', YIcons.desktop),
  privacy('Privacy', YIcons.history),
  updates('Updates', YIcons.refresh),
  reset('Reset', YIcons.delete);

  const SettingsSection(this.title, this.icon);
  final String title;
  final IconData icon;

  bool get visible => switch (this) {
    auto => Platform.isAndroid,
    desktop => isDesktop,
    _ => true,
  };
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({this.section, super.key});
  final String? section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final w = MediaQuery.sizeOf(context).width;
    final current = SettingsSection.values.asNameMap()[section];
    final sections = SettingsSection.values.where((s) => s.visible).toList();

    Widget row(IconData icon, String title, {required bool sel, VoidCallback? onTap, bool chevron = true}) => ListTile(
      selected: sel,
      selectedTileColor: c.text1.withValues(alpha: 0.08),
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(color: sel ? c.accent : c.text1.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(9)),
        child: Icon(icon, size: 18, color: sel ? c.onAccent : c.text1),
      ),
      title: Text(title, style: TypeScale.bodyStrong.copyWith(color: c.text1)),
      trailing: chevron ? Icon(YIcons.chevronRight, color: c.text2, size: 18) : null,
      onTap: onTap,
    );

    Widget list({SettingsSection? selected}) {
      final rows = [
        for (final s in sections)
          row(
            s.icon,
            s.title,
            sel: s == selected,
            chevron: selected == null,
            onTap: () => s == selected ? null : (selected == null ? context.push('/you/settings/${s.name}') : context.go('/you/settings/${s.name}')),
          ),
      ];
      return ListView(
        padding: const EdgeInsets.symmetric(vertical: Space.s),
        children: [
          SettingsGroup(children: rows.sublist(0, rows.length - 1)),
          const SizedBox(height: Space.m),
          SettingsGroup(
            children: [
              row(YIcons.info, 'About', sel: false, onTap: () => context.push('/you/about')),
              rows.last,
            ],
          ),
          const SizedBox(height: Layout.scrollEnd),
        ],
      );
    }

    final back = GoRouter.of(context).canPop() ? YIconButton(icon: YIcons.back, label: 'Back', onPressed: () => context.pop()) : null;

    if (w >= Layout.expandedMin) {
      final sel = current ?? SettingsSection.playback;
      return Scaffold(
        backgroundColor: c.bg,
        appBar: AppBar(
          backgroundColor: c.bg,
          leading: back,
          title: Text('Settings', style: TypeScale.title2.copyWith(color: c.text1)),
        ),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 280, child: list(selected: sel)),
            VerticalDivider(width: 1, color: c.line),
            Expanded(
              child: Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: _SectionBody(section: sel),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        leading: back,
        title: Text(current?.title ?? 'Settings', style: TypeScale.title2.copyWith(color: c.text1)),
      ),
      body: current == null ? list() : _SectionBody(section: current),
    );
  }
}

class _SectionBody extends ConsumerWidget {
  const _SectionBody({required this.section});
  final SettingsSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(settingsTickProvider);
    final s = ref.read(servicesProvider);
    final children = switch (section) {
      SettingsSection.playback => _playback(context, s),
      SettingsSection.quality => _quality(context, s),
      SettingsSection.downloads => _downloads(context, s),
      SettingsSection.storage => [const _Storage()],
      SettingsSection.appearance => _appearance(context, s),
      SettingsSection.home => _home(context, ref, s),
      SettingsSection.sync => [const _SyncSection()],
      SettingsSection.library => [const _LibrarySection()],
      SettingsSection.auto => _auto(context, s),
      SettingsSection.desktop => _desktop(context, s),
      SettingsSection.privacy => _privacy(context, ref, s),
      SettingsSection.updates => _updates(context, ref, s),
      SettingsSection.reset => [const _ResetSection()],
    };
    return ListView(
      key: PageStorageKey(section),
      padding: const EdgeInsets.only(top: Space.s, bottom: Layout.scrollEnd),
      children: groupSettings(children),
    );
  }

  List<Widget> _playback(BuildContext context, AppServices s) {
    final st = s.settings;
    final sound = st.sound;
    return [
      _Choice<int>(
        title: 'Crossfade',
        value: st.get(Settings.crossfadeSec),
        options: const {0: 'Off', 2: '2 seconds', 4: '4 seconds', 6: '6 seconds', 8: '8 seconds', 12: '12 seconds'},
        onChanged: (v) => st.set(Settings.crossfadeSec, v),
      ),
      SwitchTile(title: 'Gapless albums', subtitle: 'No crossfade between songs on the same album', value: st.get(Settings.gaplessAlbums), onChanged: (v) => st.set(Settings.gaplessAlbums, v)),
      SwitchTile(title: 'Autoplay', subtitle: 'Keep playing similar songs when the queue ends', value: st.get(Settings.autoplay), onChanged: (v) => st.set(Settings.autoplay, v)),
      SwitchTile(title: 'Skip songs that can’t play', value: st.get(Settings.skipUnplayable), onChanged: (v) => st.set(Settings.skipUnplayable, v)),
      SwitchTile(
        title: 'Same loudness for every song',
        subtitle: 'Uses YouTube’s loudness data',
        value: sound.normalize,
        onChanged: (v) async {
          await st.setSound(sound.copyWith(normalize: v));
          await s.player.applySound();
        },
      ),
      _Choice<double>(
        title: 'Default speed',
        value: sound.speed,
        options: {0.75: '0.75×', 0.9: '0.9×', 1.0: 'Normal', 1.1: '1.1×', 1.25: '1.25×', 1.5: '1.5×'},
        onChanged: (v) async {
          await st.setSound(sound.copyWith(speed: v));
          await s.player.applySound();
        },
      ),
      _Choice<int>(
        title: 'Seek distance',
        value: st.get(Settings.seekSec),
        options: const {5: '5 seconds', 10: '10 seconds', 15: '15 seconds', 30: '30 seconds'},
        onChanged: (v) => st.set(Settings.seekSec, v),
      ),
      SwitchTile(
        title: 'Resume where you left off',
        subtitle: 'Restore the queue when YFMP opens (paused)',
        value: st.get(Settings.resumeOnLaunch),
        onChanged: (v) => st.set(Settings.resumeOnLaunch, v),
      ),
      const _Note('A play counts toward Insights after 30 seconds or half the song, whichever comes first.'),
    ];
  }

  static const _qualities = {'low': 'Low (saves data)', 'normal': 'Normal', 'high': 'High (best available)'};

  List<Widget> _quality(BuildContext context, AppServices s) {
    final st = s.settings;
    return [
      _Choice<String>(title: 'Streaming on Wi-Fi', value: st.get(Settings.streamQuality), options: _qualities, onChanged: (v) => st.set(Settings.streamQuality, v)),
      if (s.isMobile) _Choice<String>(title: 'Streaming on mobile data', value: st.get(Settings.streamQualityMobile), options: _qualities, onChanged: (v) => st.set(Settings.streamQualityMobile, v)),
      _Choice<String>(title: 'Downloads', value: st.get(Settings.downloadQuality), options: _qualities, onChanged: (v) => st.set(Settings.downloadQuality, v)),
      const _Note('High is usually Opus at about 160 kbps or AAC at 128 to 256 kbps, depending on the song.'),
    ];
  }

  List<Widget> _downloads(BuildContext context, AppServices s) {
    final st = s.settings;
    final folder = st.get(Settings.downloadFolder);
    return [
      if (s.isMobile) SwitchTile(title: 'Download over mobile data', value: st.get(Settings.downloadOnMobile), onChanged: (v) => st.set(Settings.downloadOnMobile, v)),
      _Choice<int>(
        title: 'Simultaneous downloads',
        value: st.get(Settings.parallelDownloads),
        options: const {1: '1', 2: '2', 3: '3', 4: '4', 6: '6'},
        onChanged: (v) => st.set(Settings.parallelDownloads, v),
      ),
      SwitchTile(title: 'Include lyrics', value: st.get(Settings.downloadLyrics), onChanged: (v) => st.set(Settings.downloadLyrics, v)),
      SwitchTile(
        title: 'Keep liked songs downloaded',
        subtitle: 'New likes download automatically',
        value: st.get(Settings.keepLikedDownloaded),
        onChanged: (v) => st.set(Settings.keepLikedDownloaded, v),
      ),
      _Choice<int>(
        title: 'Smart downloads',
        value: st.get(Settings.smartDownloads),
        options: const {0: 'Off', 25: 'Your 25 most played', 50: 'Your 50 most played', 100: 'Your 100 most played'},
        onChanged: (v) async {
          await st.set(Settings.smartDownloads, v);
          final n = await s.downloads.syncSmart();
          if (n > 0) showToast('Downloading ${plural(n, 'song')} you play a lot');
        },
      ),
      if (s.isDesktop)
        SettingsTile(
          title: 'Export downloads',
          subtitle: 'Copy them to a folder as Artist / Album / 01 Title, ready for other players',
          onTap: () async {
            final dir = await FilePicker.getDirectoryPath(dialogTitle: 'Export downloads to');
            if (dir == null) return;
            showToast('Exporting downloads');
            final n = await s.downloads.exportTo(dir);
            showToast(n == 0 ? 'Everything was already in that folder' : 'Exported ${plural(n, 'song')}');
          },
        ),
      if (s.isDesktop)
        SettingsTile(
          title: 'Download folder',
          subtitle: folder.isEmpty ? 'YFMP’s own folder' : folder,
          trailing: folder.isEmpty ? null : YIconButton(icon: YIcons.close, label: 'Use default', size: 18, onPressed: () => st.set(Settings.downloadFolder, '')),
          onTap: () async {
            final dir = await FilePicker.getDirectoryPath(dialogTitle: 'Download folder');
            if (dir != null) await st.set(Settings.downloadFolder, dir);
          },
        ),
      const _Note('Downloads are for playing in YFMP without internet. New downloads go to the folder above; existing ones stay where they are.'),
    ];
  }

  List<Widget> _appearance(BuildContext context, AppServices s) {
    final st = s.settings;
    final c = context.colors;
    final accent = AccentChoice.byName(st.get(Settings.accent));
    return [
      _Choice<String>(title: 'Theme', value: st.get(Settings.themeMode), options: const {'system': 'Match system', 'dark': 'Dark', 'light': 'Light'}, onChanged: (v) => st.set(Settings.themeMode, v)),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.s),
        child: Text('Accent', style: TypeScale.bodyStrong.copyWith(color: c.text1)),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.l),
        child: Wrap(
          spacing: Space.m,
          runSpacing: Space.m,
          children: [
            for (final a in AccentChoice.values)
              Semantics(
                button: true,
                selected: a == accent,
                label: a.label,
                child: Tooltip(
                  message: a.label,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => st.set(Settings.accent, a.name),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: c.brightness == Brightness.dark ? a.dark : a.lightText,
                        shape: BoxShape.circle,
                        border: Border.all(color: a == accent ? c.text1 : Colors.transparent, width: 3),
                      ),
                      child: a == accent ? Icon(YIcons.check, size: 18, color: c.brightness == Brightness.dark ? Colors.black : Colors.white) : null,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: Space.s),
      SwitchTile(title: 'Tint with cover art', subtitle: 'Colour the player and album pages from the artwork', value: st.get(Settings.coverTint), onChanged: (v) => st.set(Settings.coverTint, v)),
      _Choice<String>(
        title: 'Reduce motion',
        value: st.get(Settings.reduceMotion),
        options: const {'system': 'Match system', 'on': 'On', 'off': 'Off'},
        onChanged: (v) => st.set(Settings.reduceMotion, v),
      ),
      _Choice<String>(
        title: 'Lyrics text size',
        value: st.get(Settings.lyricsSize),
        options: const {'s': 'Small', 'm': 'Medium', 'l': 'Large', 'xl': 'Extra large'},
        onChanged: (v) => st.set(Settings.lyricsSize, v),
      ),
    ];
  }

  List<Widget> _home(BuildContext context, WidgetRef ref, AppServices s) {
    final st = s.settings;
    final regions = {'auto': 'Automatic (${chartRegions[s.region] ?? s.region})', for (final e in (chartRegions.entries.toList()..sort((a, b) => a.value.compareTo(b.value)))) e.key: e.value};
    return [
      _Choice<String>(
        title: 'Region',
        value: st.get(Settings.region),
        options: regions,
        onChanged: (v) async {
          await st.set(Settings.region, v);
          await ref.read(homeProvider.notifier).refresh(silent: true);
        },
      ),
      SwitchTile(title: 'Show your mixes', value: st.get(Settings.showMixes), onChanged: (v) => st.set(Settings.showMixes, v)),
      SwitchTile(title: 'Show charts', value: st.get(Settings.showCharts), onChanged: (v) => st.set(Settings.showCharts, v)),
      SettingsTile(
        title: 'Rebuild mixes now',
        subtitle: 'Mixes refresh once a day on their own',
        onTap: () async {
          await s.mixes.rebuild();
          ref
            ..invalidate(mixesProvider)
            ..invalidate(todaysPickProvider);
          showToast('Mixes rebuilt');
        },
      ),
    ];
  }

  List<Widget> _auto(BuildContext context, AppServices s) => [
    const _Note(
      'YFMP works with Android Auto: Home, your library and search show on the car screen, and the steering wheel controls playback.\n\n'
      'Android Auto only lists apps from the Play Store unless you allow others once:\n'
      '1. Open the Android Auto settings on your phone.\n'
      '2. Tap “Version” ten times to turn on developer settings.\n'
      '3. In the menu (⋮), open Developer settings and turn on “Unknown sources”.\n'
      '4. Connect to your car or the Android Auto desktop head unit.',
    ),
    SettingsTile(
      title: 'Open Android Auto settings',
      onTap: () => launchUrl(Uri.parse('android-app://com.google.android.projection.gearhead'), mode: LaunchMode.externalApplication),
    ),
  ];

  List<Widget> _desktop(BuildContext context, AppServices s) {
    final st = s.settings;
    return [
      _Choice<bool>(
        title: 'When you close the window',
        value: st.get(Settings.closeToTray),
        options: const {true: 'Keep playing in the tray', false: 'Quit YFMP'},
        onChanged: (v) => st.set(Settings.closeToTray, v),
      ),
      SwitchTile(
        title: 'Launch at startup',
        subtitle: 'Starts in the tray',
        value: st.get(Settings.launchAtStartup),
        onChanged: (v) async {
          await st.set(Settings.launchAtStartup, v);
          await Autostart.set(enabled: v);
        },
      ),
      SwitchTile(
        title: 'Global shortcuts',
        subtitle: 'Ctrl+Alt+Space play/pause, Ctrl+Alt+← / → previous/next, even when YFMP isn’t focused',
        value: st.get(Settings.globalHotkeys),
        onChanged: (v) => st.set(Settings.globalHotkeys, v),
      ),
      SwitchTile(title: 'Show what you’re playing in Discord', value: st.get(Settings.discord), onChanged: (v) => st.set(Settings.discord, v)),
      const _Note('Media keys and your system’s media controls always work while YFMP is running.'),
    ];
  }

  List<Widget> _privacy(BuildContext context, WidgetRef ref, AppServices s) {
    final st = s.settings;
    return [
      SwitchTile(
        title: 'Pause listening history',
        subtitle: 'New plays won’t be saved or used for mixes and insights',
        value: st.get(Settings.pauseHistory),
        onChanged: (v) => st.set(Settings.pauseHistory, v),
      ),
      SettingsTile(
        title: 'Clear search history',
        onTap: () async {
          if (await confirm(context, title: 'Clear search history?', message: 'Recent searches are removed on every synced device.', action: 'Clear')) {
            await s.library.clearSearches();
            showToast('Search history cleared');
          }
        },
      ),
      SettingsTile(
        title: 'Clear listening history',
        danger: true,
        onTap: () async {
          if (await confirm(context, title: 'Clear listening history?', message: 'This resets Insights, mixes and Today’s pick on every synced device.', action: 'Clear')) {
            await s.library.clearHistory();
            ref.invalidate(historyProvider);
            showToast('Listening history cleared');
          }
        },
      ),
      const _Note('YFMP has no analytics and no account. YouTube sees the songs you stream, like any player. If you turn on sync, your library is stored in your own Supabase project.'),
    ];
  }

  List<Widget> _updates(BuildContext context, WidgetRef ref, AppServices s) {
    final st = s.settings;
    final update = ref.watch(updateProvider).value;
    return [
      SwitchTile(title: 'Check automatically', value: st.get(Settings.autoUpdateCheck), onChanged: (v) => st.set(Settings.autoUpdateCheck, v)),
      SettingsTile(
        title: 'Check now',
        subtitle: update == null ? 'Version ${s.version}' : 'Version ${update.version} is available',
        onTap: () async {
          final u = await s.updates.check(beta: st.get(Settings.betaBuilds), force: true);
          ref.invalidate(updateProvider);
          if (u == null) {
            showToast('You’re up to date');
          } else {
            await launchUrl(Uri.parse(u.pageUrl), mode: LaunchMode.externalApplication);
          }
        },
      ),
      SwitchTile(title: 'Beta versions', subtitle: 'Get new features early; may have bugs', value: st.get(Settings.betaBuilds), onChanged: (v) => st.set(Settings.betaBuilds, v)),
      const _Note('Updates come from GitHub releases and are checked against their published checksums.'),
    ];
  }
}

/// A setting with a few named values; opens a picker dialog.
/// Puts each run of rows between section labels and notes into one rounded
/// box (pure layout; labels, notes and spacers stay outside).
List<Widget> groupSettings(List<Widget> children) {
  final out = <Widget>[];
  var run = <Widget>[];
  void flush() {
    if (run.isNotEmpty) out.add(SettingsGroup(children: run));
    run = <Widget>[];
  }

  for (final w in children) {
    if (w is _Header || w is _Note || w is SizedBox || w is Divider || w is _DownloadsByAlbum) {
      flush();
      if (w is! Divider) out.add(w);
    } else {
      run.add(w);
    }
  }
  flush();
  return out;
}

class _Choice<T> extends StatelessWidget {
  const _Choice({required this.title, required this.value, required this.options, required this.onChanged});
  final String title;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SettingsTile(
      title: title,
      subtitle: options[value] ?? '$value',
      onTap: () async {
        final picked = await showDialog<T>(
          context: context,
          builder: (ctx) => SimpleDialog(
            backgroundColor: c.surface2,
            title: Text(title, style: TypeScale.headline.copyWith(color: c.text1)),
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: SingleChildScrollView(
                  child: RadioGroup<T>(
                    groupValue: value,
                    onChanged: (v) => Navigator.pop(ctx, v),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final e in options.entries)
                          RadioListTile<T>(
                            value: e.key,
                            title: Text(e.value, style: TypeScale.body.copyWith(color: c.text1)),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
        if (picked != null && picked != value) onChanged(picked);
      },
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, Space.m),
    child: Text(text, style: TypeScale.subhead.copyWith(color: context.colors.text2)),
  );
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.l, Space.xl, Space.l, Space.xs),
    child: Text(text, style: TypeScale.footnote.copyWith(color: context.colors.text2)),
  );
}

class _Storage extends ConsumerWidget {
  const _Storage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    final usage = ref.watch(storageUsageProvider).value;
    final st = s.settings;
    final total = usage?.values.fold<int>(0, (a, b) => a + b) ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: groupSettings([
        const _Header('Space used'),
        if (usage == null)
          const Padding(padding: EdgeInsets.all(Space.l), child: SkeletonRows(count: 3))
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.l),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Row(
                children: [
                  for (final (i, e) in usage.entries.indexed)
                    if (e.value > 0)
                      Expanded(
                        flex: (e.value * 1000 ~/ (total == 0 ? 1 : total)).clamp(1, 1000),
                        child: Container(height: 8, color: Color.lerp(c.accent, c.surface3, i / usage.length)),
                      ),
                  if (total == 0) Expanded(child: Container(height: 8, color: c.surface3)),
                ],
              ),
            ),
          ),
          for (final e in usage.entries)
            ListTile(
              dense: true,
              title: Text(e.key, style: TypeScale.body.copyWith(color: c.text1)),
              trailing: Text(formatBytes(e.value), style: TypeScale.callout.copyWith(color: c.text2)),
            ),
        ],
        const _DownloadsByAlbum(),
        _Choice<int>(
          title: 'Stream cache limit',
          value: st.get(Settings.cacheLimitMb),
          options: {0: 'Automatic (${s.isMobile ? '1 GB' : '2 GB'})', 512: '512 MB', 1024: '1 GB', 2048: '2 GB', 4096: '4 GB', 8192: '8 GB'},
          onChanged: (v) => st.set(Settings.cacheLimitMb, v),
        ),
        _Choice<int>(
          title: 'Keep cached songs for',
          value: st.get(Settings.cacheRetentionDays),
          options: const {7: '1 week', 30: '30 days', 90: '90 days'},
          onChanged: (v) => st.set(Settings.cacheRetentionDays, v),
        ),
        SettingsTile(
          title: 'Clear stream cache',
          onTap: () async {
            await s.cache.clearStreamCache();
            ref.invalidate(storageUsageProvider);
            showToast('Stream cache cleared');
          },
        ),
        SettingsTile(
          title: 'Clear artwork and lyrics',
          onTap: () async {
            await s.clearCaches();
            ref.invalidate(storageUsageProvider);
            showToast('Caches cleared');
          },
        ),
        const _Header('Backup'),
        SettingsTile(
          title: 'Back up library',
          subtitle: 'Playlists, likes, history and settings in one file. No audio.',
          onTap: () async {
            final bytes = await s.backup.build();
            final name = 'yfmp-backup-${DateTime.now().toIso8601String().substring(0, 10)}.yfmp';
            final out = await FilePicker.saveFile(dialogTitle: 'Save backup', fileName: name, bytes: Uint8List.fromList(bytes));
            if (out != null) showToast('Backup saved');
          },
        ),
        SettingsTile(
          title: 'Restore from backup',
          onTap: () async {
            final files = await FilePicker.pickFiles(dialogTitle: 'Choose a backup');
            final f = files.firstOrNull;
            if (f == null || !context.mounted) return;
            final bytes = await f.readAsBytes();
            if (!context.mounted) return;
            try {
              final preview = s.backup.preview(bytes);
              final summary = [
                for (final e in preview.counts.entries)
                  if (e.value > 0) '${e.key}: ${e.value}',
              ].join('\n');
              final replace = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Restore this backup?'),
                  content: Text('Made ${timeAgo(preview.createdAt)}.\n\n$summary'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Replace library')),
                    FilledButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Merge')),
                  ],
                ),
              );
              if (replace == null) return;
              final n = await s.backup.restore(bytes, replace: replace);
              showToast('Restored ${plural(n, 'item')}');
            } on Object {
              showToast('That file isn’t a YFMP backup, or it’s damaged.');
            }
          },
        ),
        const _Note('If sync is on, a restore merges into every synced device.'),
      ]),
    );
  }
}

class _SyncSection extends ConsumerWidget {
  const _SyncSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    final status = ref.watch(syncStatusProvider).value ?? s.sync.status;
    final devices = ref.watch(devicesProvider).value ?? const [];
    if (!status.enabled) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: groupSettings([
          const _Note('Sync keeps your library the same on all your devices and lets them control each other. It uses your own free Supabase project.'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.l),
            child: YButton(label: 'Set up sync', icon: YIcons.sync, onPressed: () => context.push('/you/sync-setup')),
          ),
        ]),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: groupSettings([
        ListTile(
          leading: Icon(status.phase == SyncPhase.idle ? YIcons.checkCircle : YIcons.sync, color: status.phase == SyncPhase.idle ? c.success : c.text1),
          title: Text(syncStatusText(status), style: TypeScale.bodyStrong.copyWith(color: c.text1)),
          subtitle: status.email == null ? null : Text(status.email!, style: TypeScale.subhead.copyWith(color: c.text2)),
          trailing: YButton(label: 'Sync now', compact: true, kind: YButtonKind.secondary, onPressed: s.sync.syncNow),
        ),
        if (status.phase == SyncPhase.schemaOld) SettingsTile(title: 'Update sync database', subtitle: 'Needs a Supabase access token once', onTap: () => context.push('/you/sync-setup')),
        if (status.phase == SyncPhase.auth) SettingsTile(title: 'Sign in again', onTap: () => context.push('/you/sync-setup')),
        if (status.phase == SyncPhase.limit || status.phase == SyncPhase.paused)
          SettingsTile(
            title: 'Open Supabase',
            subtitle: 'Restore or check your project',
            onTap: () => launchUrl(Uri.parse('https://supabase.com/dashboard/projects'), mode: LaunchMode.externalApplication),
          ),
        SettingsTile(
          title: 'This device’s name',
          subtitle: s.settings.get(Settings.deviceName),
          onTap: () async {
            final name = await promptText(context, title: 'Device name', initial: s.settings.get(Settings.deviceName), maxLength: 40);
            if (name != null && name.trim().isNotEmpty) await s.settings.set(Settings.deviceName, name.trim());
          },
        ),
        SettingsTile(
          title: 'Add a device',
          subtitle: 'Show a code to scan or paste on your other device',
          onTap: () => showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: c.surface2,
              title: const Text('Add a device'),
              content: const SizedBox(width: 320, child: SingleChildScrollView(child: PairCodeCard())),
              actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done'))],
            ),
          ),
        ),
        if (devices.isNotEmpty) ...[
          const _Header('Devices online'),
          for (final d in devices)
            ListTile(
              leading: Icon(platformIcon(d.platform), color: c.text1),
              title: Text(d.name, style: TypeScale.body.copyWith(color: c.text1)),
              subtitle: d.track == null
                  ? null
                  : Text(
                      'Playing ${d.track!['title'] ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.subhead.copyWith(color: c.text2),
                    ),
              onTap: () => showDevicesSheet(context),
            ),
        ],
        const _Header('Leave sync'),
        SettingsTile(
          title: 'Sign out on this device',
          subtitle: 'Keeps your library here; it just stops syncing',
          onTap: () async {
            if (await confirm(context, title: 'Sign out on this device?', message: 'Your library stays on this device. Other devices keep syncing.', action: 'Sign out', danger: false)) {
              await s.connect.stop();
              await s.sync.signOut();
            }
          },
        ),
        SettingsTile(
          title: 'Disconnect sync everywhere',
          onTap: () async {
            if (await confirm(context, title: 'Disconnect every device?', message: 'All devices sign out. Your data stays in Supabase and on each device.', action: 'Disconnect')) {
              await s.connect.stop();
              await s.sync.signOut(everywhere: true);
            }
          },
        ),
        SettingsTile(
          title: 'Delete cloud data',
          danger: true,
          onTap: () async {
            if (await confirm(context, title: 'Delete your cloud data?', message: 'Every YFMP row in your Supabase project is deleted. Each device keeps its own library.', typeToConfirm: 'DELETE')) {
              await s.connect.stop();
              await s.sync.deleteCloudData();
              showToast('Cloud data deleted');
            }
          },
        ),
      ]),
    );
  }
}

class _LibrarySection extends ConsumerWidget {
  const _LibrarySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    final folders = ref.watch(localFoldersProvider).value ?? const [];
    final local = ref.watch(localTracksProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: groupSettings([
        _Note('Play your own audio files next to everything else. ${plural(local.length, 'file')} on this device.'),
        const _Header('Folders'),
        for (final f in folders)
          ListTile(
            leading: Icon(YIcons.folderAdd, color: c.text1),
            title: Text(
              f.path,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TypeScale.body.copyWith(color: c.text1),
            ),
            trailing: YIconButton(icon: YIcons.close, label: 'Remove folder', size: 18, color: c.text2, onPressed: () => s.local.removeFolder(f.path)),
          ),
        if (!Platform.isIOS)
          SettingsTile(
            title: 'Add a folder',
            onTap: () async {
              final dir = await FilePicker.getDirectoryPath(dialogTitle: 'Add a music folder');
              if (dir == null) return;
              await s.local.addFolder(dir);
              showToast('Scanning $dir');
            },
          ),
        SettingsTile(
          title: 'Import files',
          subtitle: Platform.isIOS ? 'Files are copied into YFMP' : null,
          onTap: () async {
            final files = await FilePicker.pickFiles(dialogTitle: 'Import music', type: FileType.audio);
            final paths = [for (final f in files) ?f.path];
            if (paths.isEmpty) return;
            final n = await s.local.importFiles(paths);
            showToast('Added ${plural(n, 'file')}');
          },
        ),
        if (folders.isNotEmpty)
          SettingsTile(
            title: 'Rescan folders',
            onTap: () async {
              await s.local.rescanAll();
              showToast('Folders rescanned');
            },
          ),
        if (s.isDesktop) const _Note('You can also drop files or folders onto the YFMP window.'),
      ]),
    );
  }
}

class _ResetSection extends ConsumerWidget {
  const _ResetSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.read(servicesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: groupSettings([
        SettingsTile(
          title: 'Clear caches',
          subtitle: 'Stream cache, artwork and lyrics. Your library stays.',
          onTap: () async {
            await s.clearCaches();
            ref.invalidate(storageUsageProvider);
            showToast('Caches cleared');
          },
        ),
        SettingsTile(
          title: 'Reset app',
          subtitle: 'Caches, this device’s settings and sync sign-in. Keeps your library and downloads.',
          onTap: () async {
            if (!await confirm(context, title: 'Reset YFMP?', message: 'Your library and downloads stay. You’ll go through setup again.', action: 'Reset')) return;
            await s.resetApp();
            if (context.mounted) context.go('/onboarding');
          },
        ),
        SettingsTile(
          title: 'Erase everything',
          danger: true,
          subtitle: 'Library, downloads, history and settings on this device',
          onTap: () async {
            if (!await confirm(
              context,
              title: 'Erase everything on this device?',
              message: 'This can’t be undone. Data in your Supabase project is not touched.',
              action: 'Erase',
              typeToConfirm: 'ERASE',
            )) {
              return;
            }
            await s.eraseEverything();
            if (context.mounted) context.go('/onboarding');
          },
        ),
      ]),
    );
  }
}

/// Storage › Downloads by album: what takes space, with remove per album
/// and remove all.
class _DownloadsByAlbum extends ConsumerWidget {
  const _DownloadsByAlbum();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    final map = ref.watch(downloadMapProvider).value ?? const {};
    final done = map.values.where((d) => d.state == 'done').length;
    if (done == 0) return const SizedBox.shrink();
    return FutureBuilder(
      key: ValueKey(done),
      future: s.downloads.finished(),
      builder: (context, snap) {
        final groups = byAlbum([for (final (t, r) in snap.data ?? const <(Track, DownloadRow)>[]) (t, r.bytesDone)]);
        if (groups.isEmpty) return const SizedBox.shrink();
        final total = groups.fold<int>(0, (a, g) => a + g.bytes);
        Future<void> removeGroup(String what, List<Track> tracks) async {
          final ok = await confirm(context, title: 'Remove $what?', message: '${plural(tracks.length, 'song')} will need internet to play.', action: 'Remove');
          if (!ok) return;
          await s.downloads.removeMany(tracks.map((t) => t.id));
          ref.invalidate(storageUsageProvider);
          showToast('Removed ${plural(tracks.length, 'download')}');
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: groupSettings([
            const _Header('Downloads by album'),
            for (final g in groups.take(30))
              ListTile(
                dense: true,
                title: Text(
                  g.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.body.copyWith(color: c.text1),
                ),
                subtitle: Text(
                  [if (g.artist.isNotEmpty) g.artist, plural(g.tracks.length, 'song')].join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.footnote.copyWith(color: c.text2),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(formatBytes(g.bytes), style: TypeScale.callout.copyWith(color: c.text2)),
                    YIconButton(icon: YIcons.delete, label: 'Remove ${g.title} downloads', size: 18, onPressed: () => removeGroup('${g.title} downloads', g.tracks)),
                  ],
                ),
              ),
            if (groups.length > 30) _Note('And ${plural(groups.length - 30, 'more album')}.'),
            SettingsTile(
              title: 'Remove all downloads',
              subtitle: formatBytes(total),
              onTap: () => removeGroup('all downloads', [for (final g in groups) ...g.tracks]),
            ),
          ]),
        );
      },
    );
  }
}
