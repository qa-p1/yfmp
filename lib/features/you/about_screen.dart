import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yf_kit/yf_kit.dart' show YfWordmark;

import '../../app/providers.dart';
import '../../app/services.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/logging/log.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/audio/playback_timings.dart';
import '../../engine/update/update_checker.dart';
import '../common/art_glow.dart';
import '../common/sheets.dart';
import '../common/toast.dart';
import '../settings/settings_screen.dart';

const repoUrl = 'https://github.com/qa-p1/yfmp';

/// About (spec 03 §10.13): version, updates, logs for bug reports, licenses.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  Future<void> _exportLogs(AppServices s) async {
    final lines = ['yfmp ${s.version} on ${Platform.operatingSystem} ${Platform.operatingSystemVersion}', ...Log.recent()].join('\n');
    final path = Log.filePath;
    final full = path != null && File(path).existsSync() ? Log.redact(await File(path).readAsString()) : lines;
    Uri? out;
    try {
      out = await FilePicker.saveFile(dialogTitle: 'Save logs', fileName: 'yfmp-logs.txt', mimeType: 'text/plain', bytes: utf8.encode(full));
    } on Object catch (e) {
      Log.w('about', 'no file dialog here', e);
    }
    if (out == null) {
      await Clipboard.setData(ClipboardData(text: full.length > 200000 ? full.substring(full.length - 200000) : full));
      showToast('Logs copied. Paste them into your bug report.');
      return;
    }
    showToast('Logs saved');
  }

  static String _ms(Duration? d) => d == null ? '–' : '${d.inMilliseconds} ms';

  static String _speedLine(PlaybackTimings t) {
    final p50 = t.percentile(PlaySource.stream, 50);
    if (p50 == null) return 'Time from tap to sound, measured as you play';
    return 'Streams start in ${_ms(p50)} (typical)';
  }

  void _showSpeed(BuildContext context, PlaybackTimings t) {
    final c = context.colors;
    String row(PlaySource src, String label) {
      final n = t.all.where((x) => x.source == src).length;
      return '$label: ${_ms(t.percentile(src, 50))} typical, ${_ms(t.percentile(src, 95))} slowest 1 in 20 ($n plays)';
    }

    unawaited(
      showYSheet<void>(
        context,
        builder: (ctx) => ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: Space.m),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Playback speed',
                    style: TypeScale.title2.copyWith(color: c.text1),
                  ),
                  const SizedBox(height: Space.xs),
                  Text('Time from tap to sound for your last ${t.all.length} plays.', style: TypeScale.subhead.copyWith(color: c.text2)),
                ],
              ),
            ),
            SettingsGroup(
              children: [
                for (final (src, label) in [(PlaySource.stream, 'Streamed'), (PlaySource.cache, 'From cache'), (PlaySource.file, 'Downloads and own files')])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.m),
                    child: Text(row(src, label), style: TypeScale.callout.copyWith(color: c.text1)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.read(servicesProvider);
    ref.watch(settingsTickProvider);
    final update = ref.watch(updateProvider);
    return LargeTitlePage(
      background: const ArtGlow(),
      title: 'About',
      slivers: [
        SliverToBoxAdapter(
          child: Gutter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const YfWordmark('yfmp', size: 56),
                const SizedBox(height: Space.xs),
                Text('Your fav music player, version ${s.version}', style: TypeScale.subhead.copyWith(color: c.text2)),
                const SizedBox(height: Space.m),
                Text(
                  'Free and open source. No accounts, no ads, no tracking. Music comes from YouTube Music; your library lives on your devices and, if you turn on sync, in your own Supabase project.',
                  style: TypeScale.body.copyWith(color: c.text2),
                ),
                const SizedBox(height: Space.xl),
              ],
            ),
          ),
        ),
        SliverList.list(
          children: [
            SettingsGroup(
              children: [
                SettingsTile(
                  title: 'Check for updates',
                  subtitle: switch (update) {
                    AsyncData(:final value) when value != null => 'Version ${value.version} is available',
                    AsyncData() => 'You’re up to date',
                    AsyncError() => 'Couldn’t check right now',
                    _ => 'Checking…',
                  },
                  onTap: () async {
                    final AvailableUpdate? u;
                    try {
                      u = await s.updates.check(beta: s.settings.get(Settings.betaBuilds), force: true);
                    } on UpdateCheckFailed {
                      showToast('Couldn’t check for updates. Check your connection and try again.');
                      return;
                    } finally {
                      if (context.mounted) ref.invalidate(updateProvider);
                    }
                    if (u != null) {
                      await launchUrl(Uri.parse(u.pageUrl), mode: LaunchMode.externalApplication);
                    } else {
                      showToast('You’re up to date');
                    }
                  },
                ),
                SwitchTile(
                  title: 'Check automatically',
                  value: s.settings.get(Settings.autoUpdateCheck),
                  onChanged: (v) async {
                    await s.settings.set(Settings.autoUpdateCheck, v);
                    if (context.mounted) ref.invalidate(updateProvider);
                  },
                ),
                SwitchTile(
                  title: 'Include beta versions',
                  value: s.settings.get(Settings.betaBuilds),
                  onChanged: (v) async {
                    await s.settings.set(Settings.betaBuilds, v);
                    if (context.mounted) ref.invalidate(updateProvider);
                  },
                ),
              ],
            ),
            const SizedBox(height: Space.l),
            SettingsGroup(
              children: [
                SettingsTile(title: 'Playback speed', subtitle: _speedLine(s.player.timings), onTap: () => _showSpeed(context, s.player.timings)),
                SettingsTile(title: 'Export logs', subtitle: 'Secrets and stream links are removed', onTap: () => _exportLogs(s)),
                SettingsTile(
                  title: 'Report a problem',
                  onTap: () => launchUrl(Uri.parse('$repoUrl/issues/new'), mode: LaunchMode.externalApplication),
                ),
              ],
            ),
            const SizedBox(height: Space.l),
            SettingsGroup(
              children: [
                SettingsTile(
                  title: 'Source code',
                  subtitle: repoUrl.replaceFirst('https://', ''),
                  onTap: () => launchUrl(Uri.parse(repoUrl), mode: LaunchMode.externalApplication),
                ),
                SettingsTile(
                  title: 'Open-source licenses',
                  onTap: () => showLicensePage(context: context, applicationName: 'yfmp', applicationVersion: s.version),
                ),
              ],
            ),
            const SizedBox(height: Space.l),
            const ResetSettings(),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.l, Space.xl, Space.l),
              child: Row(
                children: [
                  Icon(YIcons.info, size: 16, color: c.text3),
                  const SizedBox(width: Space.s),
                  Expanded(
                    child: Text('yfmp isn’t affiliated with YouTube or Google.', style: TypeScale.footnote.copyWith(color: c.text3)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Layout.scrollEnd),
          ],
        ),
      ],
    );
  }
}
