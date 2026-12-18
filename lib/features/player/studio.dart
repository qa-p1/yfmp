import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/springs.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/audio/filter_chain.dart';
import '../common/menus.dart';
import '../common/sheets.dart';
import '../common/toast.dart';

Future<void> showStudioSheet(BuildContext context) => showYSheet<void>(
  context,
  builder: (ctx) => SizedBox(height: MediaQuery.sizeOf(ctx).height * 0.78, child: const StudioPanel()),
);

/// Studio (spec 03 §9.5): Playback · Sound · Timer · Markers.
class StudioPanel extends ConsumerStatefulWidget {
  const StudioPanel({super.key});

  @override
  ConsumerState<StudioPanel> createState() => _StudioPanelState();
}

class _StudioPanelState extends ConsumerState<StudioPanel> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.m),
        child: Text(
          'Studio',
          style: TypeScale.title2.copyWith(color: context.colors.text1, fontWeight: FontWeight.w800),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.l),
        child: SegmentedTabs(labels: const ['Playback', 'Sound', 'Timer', 'Markers'], index: _tab, onChanged: (i) => setState(() => _tab = i)),
      ),
      Expanded(
        // Each tab fades and drifts in from the side it sits on.
        child: AnimatedSwitcher(
          duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
          switchInCurve: YCurves.glide,
          switchOutCurve: Curves.easeIn,
          layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.02), end: Offset.zero).animate(a),
              child: child,
            ),
          ),
          child: ListView(
            key: ValueKey(_tab),
            padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.x3),
            children: [
              switch (_tab) {
                0 => const _PlaybackTab(),
                1 => const _SoundTab(),
                2 => const _TimerTab(),
                _ => const _MarkersTab(),
              },
            ],
          ),
        ),
      ),
    ],
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text, [this.value]);
  final String text;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: Space.l, bottom: Space.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: TypeScale.bodyStrong.copyWith(color: c.text1)),
          ),
          if (value != null) Text(value!, style: TypeScale.time.copyWith(color: c.text2)),
        ],
      ),
    );
  }
}

class _PlaybackTab extends ConsumerWidget {
  const _PlaybackTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(settingsTickProvider);
    final s = ref.read(servicesProvider);
    final snd = s.settings.sound;
    final crossfade = s.settings.get(Settings.crossfadeSec);
    final seek = s.settings.get(Settings.seekSec);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label('Speed', '${snd.speed.toStringAsFixed(2)}×'),
        Slider(value: snd.speed, min: 0.5, max: 2, divisions: 30, label: '${snd.speed.toStringAsFixed(2)}×', onChanged: s.player.setSpeed),
        Wrap(
          spacing: Space.s,
          children: [
            for (final p in const [0.75, 1.0, 1.25, 1.5]) YChip(label: '$p×', selected: snd.speed == p, onTap: () => s.player.setSpeed(p)),
          ],
        ),
        SwitchTile(
          inset: false,
          title: 'Preserve pitch',
          value: snd.preservePitch,
          onChanged: (v) => s.settings.setSound(snd.copyWith(preservePitch: v)),
        ),
        _Label('Seek distance', '$seek s'),
        Wrap(
          spacing: Space.s,
          children: [
            for (final x in const [5, 10, 15, 30]) YChip(label: '$x s', selected: seek == x, onTap: () => s.settings.set(Settings.seekSec, x)),
          ],
        ),
        _Label('Crossfade', crossfade == 0 ? 'Off (gapless)' : '$crossfade s'),
        Slider(value: crossfade.toDouble(), max: 12, divisions: 12, onChanged: (v) => s.settings.set(Settings.crossfadeSec, v.round())),
        SwitchTile(
          inset: false,
          title: 'Autoplay radio',
          subtitle: 'Similar songs when the queue ends',
          value: s.settings.get(Settings.autoplay),
          onChanged: (v) => s.settings.set(Settings.autoplay, v),
        ),
        SwitchTile(inset: false, title: 'Skip unplayable songs', value: s.settings.get(Settings.skipUnplayable), onChanged: (v) => s.settings.set(Settings.skipUnplayable, v)),
      ],
    );
  }
}

class _SoundTab extends ConsumerWidget {
  const _SoundTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    ref.watch(settingsTickProvider);
    final s = ref.read(servicesProvider);
    final snd = s.settings.sound;
    final saved = ref.watch(eqPresetsProvider).value ?? const [];
    Future<void> set(SoundSettings x) => s.settings.setSound(x);
    String band(int hz) => hz >= 1000 ? '${hz ~/ 1000}k' : '$hz';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchTile(
          inset: false,
          title: 'Equalizer',
          value: snd.eqEnabled,
          onChanged: (v) => set(snd.copyWith(eqEnabled: v)),
        ),
        Opacity(
          opacity: snd.eqEnabled ? 1 : 0.5,
          child: IgnorePointer(
            ignoring: !snd.eqEnabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: Space.s,
                  runSpacing: Space.s,
                  children: [
                    for (final e in eqPresets.entries)
                      YChip(
                        label: e.key,
                        selected: snd.presetName == e.key,
                        onTap: () => set(snd.copyWith(gains: e.value, presetName: e.key)),
                      ),
                    for (final p in saved)
                      YChip(
                        label: p.name,
                        selected: snd.presetName == p.name,
                        onTap: () => set(snd.copyWith(gains: (jsonDecode(p.gainsJson) as List<Object?>).map((e) => (e! as num).toDouble()).toList(), preampDb: p.preampDb, presetName: p.name)),
                      ),
                    YChip(
                      label: 'Save preset',
                      icon: YIcons.add,
                      selected: false,
                      onTap: () async {
                        final name = await promptText(context, title: 'Save preset', hint: 'Name', maxLength: 40);
                        if (name == null || name.trim().isEmpty) return;
                        await s.library.saveEqPreset(name.trim(), snd.gains, snd.preampDb);
                        await set(snd.copyWith(presetName: name.trim()));
                        showToast('Preset saved');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: Space.l),
                SizedBox(
                  height: 200,
                  child: Row(
                    children: [
                      for (var i = 0; i < eqBands.length; i++)
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                child: RotatedBox(
                                  quarterTurns: 3,
                                  child: Semantics(
                                    label: '${band(eqBands[i])} hertz',
                                    child: Slider(
                                      value: snd.gains[i],
                                      min: -12,
                                      max: 12,
                                      divisions: 48,
                                      onChanged: (v) {
                                        final g = [...snd.gains]..[i] = v;
                                        unawaited(set(snd.copyWith(gains: g, presetName: 'Custom')));
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              Text(band(eqBands[i]), style: TypeScale.micro.copyWith(color: c.text2)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                _Label('Preamp', '${snd.preampDb.toStringAsFixed(1)} dB'),
                Slider(
                  value: snd.preampDb,
                  min: -12,
                  max: 12,
                  divisions: 48,
                  onChanged: (v) => set(snd.copyWith(preampDb: v)),
                ),
              ],
            ),
          ),
        ),
        if (FilterSupport.current(isLinux: Platform.isLinux).has('pan')) ...[
          _Label('Balance', snd.balance == 0 ? 'Centre' : (snd.balance < 0 ? 'L ${(-snd.balance * 100).round()}' : 'R ${(snd.balance * 100).round()}')),
          Slider(
            value: snd.balance,
            min: -1,
            max: 1,
            divisions: 20,
            onChanged: (v) => set(snd.copyWith(balance: v)),
          ),
        ],
        SwitchTile(
          inset: false,
          title: 'Mono',
          value: snd.mono,
          onChanged: (v) => set(snd.copyWith(mono: v)),
        ),
        SwitchTile(
          inset: false,
          title: 'Loudness normalization',
          subtitle: 'Songs play at a similar volume',
          value: snd.normalize,
          onChanged: (v) => set(snd.copyWith(normalize: v)),
        ),
      ],
    );
  }
}

class _TimerTab extends ConsumerStatefulWidget {
  const _TimerTab();

  @override
  ConsumerState<_TimerTab> createState() => _TimerTabState();
}

class _TimerTabState extends ConsumerState<_TimerTab> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final st = ref.watch(playbackProvider).value;
    ref.watch(settingsTickProvider);
    final s = ref.read(servicesProvider);
    final fade = s.settings.get(Settings.sleepFadeSec);
    final remaining = st?.sleepAt?.difference(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (remaining != null || (st?.sleepAtEndOfTrack ?? false))
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Space.l),
            decoration: BoxDecoration(color: c.surface2, borderRadius: BorderRadius.circular(Radii.card)),
            child: Row(
              children: [
                Icon(YIcons.sleepActive, color: c.accentText),
                const SizedBox(width: Space.m),
                Expanded(
                  child: Text(remaining != null ? 'Stops in ${formatClock(remaining)}' : 'Stops after this song', style: TypeScale.bodyStrong.copyWith(color: c.text1)),
                ),
                YButton(label: 'Cancel', compact: true, kind: YButtonKind.secondary, onPressed: () => s.player.setSleepTimer(null)),
              ],
            ),
          ),
        const _Label('Sleep timer'),
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            for (final m in const [15, 30, 45, 60])
              YChip(
                label: '$m min',
                selected: false,
                onTap: () => s.player.setSleepTimer(Duration(minutes: m)),
              ),
            YChip(label: 'End of song', selected: st?.sleepAtEndOfTrack ?? false, onTap: () => s.player.setSleepTimer(null, endOfTrack: true)),
            YChip(
              label: 'Custom',
              selected: false,
              onTap: () async {
                final v = await promptText(context, title: 'Sleep in (minutes)', hint: '1–1440', maxLength: 4, confirm: 'Start');
                final n = int.tryParse(v ?? '');
                if (n != null && n >= 1 && n <= 1440) s.player.setSleepTimer(Duration(minutes: n));
              },
            ),
          ],
        ),
        _Label('Fade before sleep', fade == 0 ? 'Off' : '$fade s'),
        Slider(value: fade.toDouble(), max: 30, divisions: 30, onChanged: (v) => s.settings.set(Settings.sleepFadeSec, v.round())),
      ],
    );
  }
}

class _MarkersTab extends ConsumerWidget {
  const _MarkersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final st = ref.watch(playbackProvider).value;
    final s = ref.read(servicesProvider);
    final t = st?.track;
    if (t == null) return Text('Play a song to set markers.', style: TypeScale.body.copyWith(color: c.text2));
    final marks = ref.watch(bookmarksProvider(t.id)).value ?? const [];
    final a = st!.loopA;
    final b = st.loopB;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label('A–B repeat', a == null ? 'Off' : '${formatClock(a)} – ${b == null ? '…' : formatClock(b)}'),
        Wrap(
          spacing: Space.s,
          children: [YButton(label: a == null ? 'Set A' : (b == null ? 'Set B' : 'Clear'), compact: true, kind: YButtonKind.secondary, onPressed: s.player.setLoopPoint)],
        ),
        const _Label('Bookmarks'),
        YButton(
          label: 'Add bookmark here',
          icon: YIcons.bookmark,
          compact: true,
          kind: YButtonKind.secondary,
          onPressed: () async {
            final pos = s.player.position.position.inMilliseconds;
            final label = await promptText(
              context,
              title: 'Bookmark at ${formatClock(Duration(milliseconds: pos))}',
              hint: 'Label (optional)',
              maxLength: 60,
              confirm: 'Add',
            );
            if (label == null) return;
            await s.library.addBookmark(t.id, pos, label: label.trim().isEmpty ? null : label.trim());
          },
        ),
        const SizedBox(height: Space.s),
        for (final m in marks)
          InkWell(
            borderRadius: BorderRadius.circular(Radii.control),
            onTap: () => s.player.seek(Duration(milliseconds: m.positionMs)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: Space.s, vertical: Space.xxs + 1),
                    decoration: BoxDecoration(color: c.text1.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(Radii.pill)),
                    child: Text(
                      formatClock(Duration(milliseconds: m.positionMs)),
                      style: TypeScale.time.copyWith(color: c.text1, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: Space.m),
                  Expanded(
                    child: Text(
                      m.label ?? 'Bookmark',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TypeScale.body.copyWith(color: c.text1),
                    ),
                  ),
                  YIconButton(icon: YIcons.delete, label: 'Delete bookmark', size: 18, color: c.text2, onPressed: () => s.library.deleteBookmark(m)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
