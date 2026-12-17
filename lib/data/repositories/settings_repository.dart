import 'dart:async';
import 'dart:convert';

import '../../engine/audio/filter_chain.dart';
import '../db/database.dart';
import 'sync_writer.dart';

/// One setting: key, default, and whether it syncs (spec 04 §18).
class SettingKey<T> {
  const SettingKey(this.key, this.defaultValue, {this.synced = false});
  final String key;
  final T defaultValue;
  final bool synced;
}

abstract final class Settings {
  static const crossfadeSec = SettingKey<int>('crossfade_sec', 0, synced: true);
  static const gaplessAlbums = SettingKey<bool>('gapless_albums', true, synced: true);
  static const autoplay = SettingKey<bool>('autoplay', true, synced: true);
  static const skipUnplayable = SettingKey<bool>('skip_unplayable', true, synced: true);
  static const seekSec = SettingKey<int>('seek_sec', 10, synced: true);
  static const resumeOnLaunch = SettingKey<bool>('resume_on_launch', true);
  static const streamQuality = SettingKey<String>('stream_quality', 'high');
  static const streamQualityMobile = SettingKey<String>('stream_quality_mobile', 'normal');
  static const downloadQuality = SettingKey<String>('download_quality', 'high');

  /// Ids of pinned recent searches, comma-separated (kept at the top).
  static const pinnedSearches = SettingKey<String>('pinned_searches', '', synced: true);
  static const downloadOnMobile = SettingKey<bool>('download_on_mobile', false);
  static const parallelDownloads = SettingKey<int>('parallel_downloads', 3);
  static const downloadLyrics = SettingKey<bool>('download_lyrics', true);
  static const cacheLimitMb = SettingKey<int>('cache_limit_mb', 0); // 0 = platform default
  static const cacheRetentionDays = SettingKey<int>('cache_retention_days', 30);
  static const themeMode = SettingKey<String>('theme_mode', 'system', synced: true);
  static const accent = SettingKey<String>('accent', 'crimson', synced: true);
  static const coverTint = SettingKey<bool>('cover_tint', true, synced: true);
  static const reduceMotion = SettingKey<String>('reduce_motion', 'system');
  static const lyricsSize = SettingKey<String>('lyrics_size', 'm', synced: true);
  static const region = SettingKey<String>('region', 'auto', synced: true);
  static const showMixes = SettingKey<bool>('show_mixes', true, synced: true);
  static const showCharts = SettingKey<bool>('show_charts', true, synced: true);
  static const sound = SettingKey<String>('sound', '{}', synced: true);
  static const balanceMono = SettingKey<String>('balance_mono', '{}');
  static const sleepFadeSec = SettingKey<int>('sleep_fade_sec', 10, synced: true);
  static const closeToTray = SettingKey<bool>('close_to_tray', true);
  static const launchAtStartup = SettingKey<bool>('launch_at_startup', false);
  static const discord = SettingKey<bool>('discord', false);
  static const pauseHistory = SettingKey<bool>('pause_history', false, synced: true);
  static const autoUpdateCheck = SettingKey<bool>('auto_update_check', true);
  static const betaBuilds = SettingKey<bool>('beta_builds', false);
  static const globalHotkeys = SettingKey<bool>('global_hotkeys', false);
  static const downloadFolder = SettingKey<String>('download_folder', '');
  static const deviceName = SettingKey<String>('device_name', '');
  static const keepLikedDownloaded = SettingKey<bool>('keep_liked_downloaded', false);

  /// Keep this many of your most played songs downloaded; 0 = off.
  static const smartDownloads = SettingKey<int>('smart_downloads', 0);
}

/// Typed settings over `settings_synced` + `settings_device`, cached in
/// memory and observable. Every change saves instantly.
class SettingsRepository {
  SettingsRepository(this.db, this.sync);

  final AppDatabase db;
  final SyncWriter sync;
  final Map<String, Object?> _values = {};
  final _changes = StreamController<String>.broadcast();

  Stream<String> get changes => _changes.stream;

  Future<void> load() async {
    for (final r in await db.select(db.settingsDevice).get()) {
      _values[r.key] = jsonDecode(r.valueJson);
    }
    for (final r in await db.select(db.settingsSynced).get()) {
      if (!r.deleted) _values[r.key] = jsonDecode(r.valueJson);
    }
  }

  /// Re-reads synced settings after a pull.
  Future<void> reloadSynced() async {
    for (final r in await db.select(db.settingsSynced).get()) {
      final v = r.deleted ? null : jsonDecode(r.valueJson);
      if (_values[r.key] != v) {
        _values[r.key] = v;
        _changes.add(r.key);
      }
    }
  }

  T get<T>(SettingKey<T> k) {
    final v = _values[k.key];
    return v is T ? v : k.defaultValue;
  }

  Future<void> set<T>(SettingKey<T> k, T value) async {
    _values[k.key] = value;
    _changes.add(k.key);
    final json = jsonEncode(value);
    if (k.synced) {
      final s = sync.stamp();
      final row = SyncedSettingRow(key: k.key, valueJson: json, hlc: s.hlc, deleted: false, updatedBy: s.device);
      await db.into(db.settingsSynced).insertOnConflictUpdate(row);
      await sync.enqueue('settings_synced', k.key, row.toJson());
    } else {
      await db.into(db.settingsDevice).insertOnConflictUpdate(DeviceSettingRow(key: k.key, valueJson: json));
    }
  }

  Stream<T> watch<T>(SettingKey<T> k) async* {
    yield get(k);
    yield* _changes.stream.where((c) => c == k.key).map((_) => get(k));
  }

  SoundSettings get sound {
    final base = SoundSettings.fromJson(_decode(get(Settings.sound)));
    final bm = _decode(get(Settings.balanceMono));
    return base.copyWith(balance: (bm['balance'] as num?)?.toDouble() ?? 0, mono: bm['mono'] as bool? ?? false);
  }

  Future<void> setSound(SoundSettings s) async {
    final j = s.toJson()
      ..remove('balance')
      ..remove('mono');
    await set(Settings.sound, jsonEncode(j));
    await set(Settings.balanceMono, jsonEncode({'balance': s.balance, 'mono': s.mono}));
  }

  static Map<String, Object?> _decode(String s) {
    try {
      final v = jsonDecode(s);
      return v is Map ? v.cast() : <String, Object?>{};
    } on FormatException {
      return <String, Object?>{};
    }
  }
}
