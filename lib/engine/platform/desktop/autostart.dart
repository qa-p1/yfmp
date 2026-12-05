import 'dart:io';

import '../../../core/logging/log.dart';

/// Launch at login (Settings › Desktop). Uses each OS's own mechanism:
/// an XDG autostart entry, the per-user Run key, or a LaunchAgent.
abstract final class Autostart {
  static String get _exe => Platform.resolvedExecutable;

  static File _linuxFile() => File('${Platform.environment['XDG_CONFIG_HOME'] ?? '${Platform.environment['HOME']}/.config'}/autostart/yfmp.desktop');

  static File _macFile() => File('${Platform.environment['HOME']}/Library/LaunchAgents/app.yfmp.player.plist');

  static const _runKey = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';

  static Future<void> set({required bool enabled, bool minimized = true}) async {
    try {
      final args = minimized ? ' --minimized' : '';
      if (Platform.isLinux) {
        final f = _linuxFile();
        if (!enabled) {
          if (f.existsSync()) await f.delete();
          return;
        }
        await f.parent.create(recursive: true);
        await f.writeAsString('[Desktop Entry]\nType=Application\nName=YFMP\nExec="$_exe"$args\nX-GNOME-Autostart-enabled=true\nTerminal=false\n');
      } else if (Platform.isWindows) {
        final r = enabled ? await Process.run('reg', ['add', _runKey, '/v', 'YFMP', '/t', 'REG_SZ', '/d', '"$_exe"$args', '/f']) : await Process.run('reg', ['delete', _runKey, '/v', 'YFMP', '/f']);
        if (r.exitCode != 0 && enabled) Log.w('autostart', 'reg failed', r.stderr);
      } else if (Platform.isMacOS) {
        final f = _macFile();
        if (!enabled) {
          if (f.existsSync()) await f.delete();
          return;
        }
        await f.parent.create(recursive: true);
        final argXml = minimized ? '<string>--minimized</string>' : '';
        await f.writeAsString('''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>app.yfmp.player</string>
<key>ProgramArguments</key><array><string>$_exe</string>$argXml</array>
<key>RunAtLoad</key><true/>
</dict></plist>
''');
      }
    } on Object catch (e) {
      Log.w('autostart', 'could not change launch at startup', e);
    }
  }
}
