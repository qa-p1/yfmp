// tray_manager 0.9 / window_manager 0.7 moved to nativeapi; their legacy
// bridges keep the documented API until we port (see decisions log).
// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:tray_manager/legacy.dart';
import 'package:window_manager/legacy.dart';

import '../../../core/logging/log.dart';
import '../../../data/repositories/library_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../audio/playback_controller.dart';
import 'discord_ipc.dart';

bool get isDesktop => Platform.isLinux || Platform.isWindows || Platform.isMacOS;

/// YFMP's Discord application id (public). Empty until registered; the
/// Discord setting then does nothing.
const discordClientId = '';

/// Tray, close-to-tray, global shortcuts and Discord status (spec 04 §16).
class DesktopIntegration with TrayListener, WindowListener {
  DesktopIntegration({required this.player, required this.settings, required this.library, this.onShowToast, this.onMiniPlayer});

  final PlaybackController player;
  final SettingsRepository settings;
  final LibraryRepository library;
  final void Function(String message)? onShowToast;
  final void Function()? onMiniPlayer;
  final _discord = DiscordIpc(discordClientId);
  final _subs = <StreamSubscription<Object?>>[];
  String? _trayTrackId;
  bool? _trayPlaying;
  DateTime? _pausedSince;
  String? _discordTrackId;
  bool _quitting = false;

  /// [hidden] starts in the tray (launched at login with `--minimized`).
  static Future<void> prepareWindow({bool hidden = false}) async {
    if (!isDesktop) return;
    await windowManager.ensureInitialized();
    const options = WindowOptions(size: Size(1280, 820), minimumSize: Size(360, 600), center: true, title: 'YFMP', titleBarStyle: TitleBarStyle.normal);
    await windowManager.waitUntilReadyToShow(options, () async {
      if (hidden) return;
      await windowManager.show();
      await windowManager.focus();
    });
  }

  Future<void> start() async {
    if (!isDesktop) return;
    windowManager.addListener(this);
    await windowManager.setPreventClose(true);
    try {
      trayManager.addListener(this);
      await trayManager.setIcon(Platform.isWindows ? 'assets/icon/tray.ico' : 'assets/icon/tray.png', isTemplate: Platform.isMacOS);
      await trayManager.setToolTip('YFMP');
      await _updateTray();
    } on Object catch (e) {
      Log.w('desktop', 'tray unavailable', e);
    }
    _subs
      ..add(
        player.states.listen((_) {
          unawaited(_updateTray());
          unawaited(_updateDiscord());
        }),
      )
      ..add(settings.watch(Settings.globalHotkeys).listen((on) => unawaited(_hotkeys(on))))
      ..add(settings.watch(Settings.discord).listen((on) => on ? unawaited(_updateDiscord(force: true)) : unawaited(_discord.clear())));
  }

  Future<void> _updateTray() async {
    final s = player.state;
    if (s.track?.id == _trayTrackId && s.playing == _trayPlaying) return;
    _trayTrackId = s.track?.id;
    _trayPlaying = s.playing;
    final t = s.track;
    try {
      await trayManager.setContextMenu(
        Menu(
          items: [
            MenuItem(key: 'now', label: t == null ? 'Nothing playing' : '${t.title} · ${t.artistLine}', disabled: true),
            MenuItem.separator(),
            MenuItem(key: 'toggle', label: s.playing ? 'Pause' : 'Play'),
            MenuItem(key: 'next', label: 'Next'),
            MenuItem(key: 'previous', label: 'Previous'),
            MenuItem(key: 'like', label: 'Like', disabled: t == null),
            MenuItem.separator(),
            MenuItem(key: 'show', label: 'Show YFMP'),
            MenuItem(key: 'mini', label: 'Mini player'),
            MenuItem(key: 'quit', label: 'Quit'),
          ],
        ),
      );
    } on Object catch (e) {
      Log.d('desktop', 'tray menu failed: $e');
    }
  }

  @override
  void onTrayIconMouseDown() => unawaited(showWindow());

  @override
  void onTrayIconRightMouseDown() => unawaited(trayManager.popUpContextMenu());

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'toggle':
        unawaited(player.toggle());
      case 'next':
        unawaited(player.next());
      case 'previous':
        unawaited(player.previous());
      case 'like':
        final t = player.state.track;
        if (t != null) unawaited(library.setLiked(t, true));
      case 'show':
        unawaited(showWindow());
      case 'mini':
        onMiniPlayer?.call();
      case 'quit':
        unawaited(quit());
    }
  }

  Future<void> showWindow() async {
    await windowManager.show();
    await windowManager.focus();
  }

  @override
  void onWindowClose() {
    if (_quitting) return;
    if (settings.get(Settings.closeToTray)) {
      unawaited(windowManager.hide());
      if (!settings.get(const SettingKey<bool>('tray_hint_shown', false))) {
        unawaited(settings.set(const SettingKey<bool>('tray_hint_shown', false), true));
        onShowToast?.call('YFMP keeps playing in the tray. Quit from the tray menu.');
      }
    } else {
      unawaited(quit());
    }
  }

  Future<void> quit() async {
    _quitting = true;
    await _discord.close();
    await player.pause();
    await player.dispose();
    try {
      await hotKeyManager.unregisterAll();
      await trayManager.destroy();
    } on Object {
      // Best effort on the way out.
    }
    await windowManager.setPreventClose(false);
    await windowManager.destroy();
    exit(0);
  }

  Future<void> _hotkeys(bool on) async {
    try {
      await hotKeyManager.unregisterAll();
      if (!on) return;
      final mods = [HotKeyModifier.control, HotKeyModifier.alt];
      await hotKeyManager.register(
        HotKey(key: PhysicalKeyboardKey.space, modifiers: mods),
        keyDownHandler: (_) => unawaited(player.toggle()),
      );
      await hotKeyManager.register(
        HotKey(key: PhysicalKeyboardKey.arrowRight, modifiers: mods),
        keyDownHandler: (_) => unawaited(player.next()),
      );
      await hotKeyManager.register(
        HotKey(key: PhysicalKeyboardKey.arrowLeft, modifiers: mods),
        keyDownHandler: (_) => unawaited(player.previous()),
      );
    } on Object catch (e) {
      Log.w('desktop', 'global shortcuts failed', e);
    }
  }

  Future<void> _updateDiscord({bool force = false}) async {
    if (!settings.get(Settings.discord)) return;
    final s = player.state;
    final t = s.track;
    if (t == null) return _discord.clear();
    if (!s.playing) {
      _pausedSince ??= DateTime.now();
      if (DateTime.now().difference(_pausedSince!) > const Duration(minutes: 5)) await _discord.clear();
      return;
    }
    _pausedSince = null;
    if (!force && t.id == _discordTrackId) return;
    _discordTrackId = t.id;
    await _discord.setActivity(title: t.title, artist: t.artistLine, elapsed: player.position.position, duration: s.duration);
  }

  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
  }
}
