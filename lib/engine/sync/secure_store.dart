import 'dart:convert';
import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/logging/log.dart';

/// Secrets (Supabase URL, publishable key, session). Uses the OS keychain;
/// on Linux without a Secret Service keyring it falls back to a 0600 file
/// in the app support directory, and [usingFallback] becomes true so
/// Settings can say "Stored without a keyring".
class SecureStore {
  SecureStore(this.fallbackDir);

  final Directory fallbackDir;
  static const _s = FlutterSecureStorage();
  bool usingFallback = false;
  Map<String, String>? _file;

  File get _path => File('${fallbackDir.path}/secrets.json');

  Future<Map<String, String>> _fileMap() async {
    if (_file != null) return _file!;
    try {
      _file = _path.existsSync() ? (jsonDecode(await _path.readAsString()) as Map).cast<String, String>() : {};
    } on Object {
      _file = {};
    }
    return _file!;
  }

  Future<void> _saveFile() async {
    await fallbackDir.create(recursive: true);
    if (!_path.existsSync()) {
      await _path.create();
      // Restrict before any secret is written.
      if (!Platform.isWindows) await Process.run('chmod', ['600', _path.path]);
    }
    await _path.writeAsString(jsonEncode(_file), flush: true);
  }

  Future<bool>? _keyring;

  /// On Linux, libsecret aborts the whole process (an uncatchable C++
  /// exception) when no Secret Service is running, so check D-Bus first.
  Future<bool> _keyringAvailable() => _keyring ??= () async {
    if (!Platform.isLinux) return true;
    DBusClient? client;
    try {
      client = DBusClient.session();
      const name = 'org.freedesktop.secrets';
      final running = await client.listNames().timeout(const Duration(seconds: 2));
      if (running.contains(name)) return true;
      final activatable = await client.listActivatableNames().timeout(const Duration(seconds: 2));
      return activatable.contains(name);
    } on Object catch (e) {
      Log.w('secure', 'no session bus', e);
      return false;
    } finally {
      await client?.close();
    }
  }();

  Future<bool> _useKeyring() async {
    if (usingFallback) return false;
    if (!await _keyringAvailable()) {
      Log.w('secure', 'no Secret Service; storing secrets in a 0600 file');
      usingFallback = true;
      return false;
    }
    return true;
  }

  Future<String?> read(String key) async {
    if (await _useKeyring()) {
      try {
        return await _s.read(key: key);
      } on Object catch (e) {
        Log.w('secure', 'keyring unavailable, using file fallback', e);
        usingFallback = true;
      }
    }
    return (await _fileMap())[key];
  }

  Future<void> write(String key, String? value) async {
    if (await _useKeyring()) {
      try {
        if (value == null) {
          await _s.delete(key: key);
        } else {
          await _s.write(key: key, value: value);
        }
        return;
      } on Object catch (e) {
        Log.w('secure', 'keyring unavailable, using file fallback', e);
        usingFallback = true;
      }
    }
    final m = await _fileMap();
    if (value == null) {
      m.remove(key);
    } else {
      m[key] = value;
    }
    await _saveFile();
  }
}
