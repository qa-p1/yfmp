import 'dart:convert';
import 'dart:io';

import '../../core/logging/log.dart';
import '../../data/db/database.dart';
import '../../data/db/row_merge.dart';

/// Counts shown before a restore.
class BackupPreview {
  const BackupPreview(this.version, this.createdAt, this.counts);
  final int version;
  final DateTime createdAt;
  final Map<String, int> counts;
}

/// Library backup (spec 10 §15): every synced table as JSON plus playlist
/// covers, gzip-compressed into one `.yfmp` file. No audio, no caches.
class BackupService {
  BackupService(this.db, {required this.coversDir});

  final AppDatabase db;
  final Directory coversDir;
  static const formatVersion = 1;

  static String fileName(DateTime d) => 'YFMP-backup-${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}.yfmp';

  Future<List<int>> build() async {
    final tables = <String, Object?>{};
    for (final t in AppDatabase.syncedTables) {
      tables[t] = await db.rawRows(t);
    }
    final covers = <String, String>{};
    if (coversDir.existsSync()) {
      for (final f in coversDir.listSync().whereType<File>()) {
        covers[f.uri.pathSegments.last] = base64Encode(await f.readAsBytes());
      }
    }
    final doc = {'format': formatVersion, 'app': 'yfmp', 'createdAt': DateTime.now().millisecondsSinceEpoch, 'tables': tables, 'covers': covers};
    return gzip.encode(utf8.encode(jsonEncode(doc)));
  }

  Future<File> writeTo(Directory dir) async {
    final f = File('${dir.path}/${fileName(DateTime.now())}');
    await f.writeAsBytes(await build(), flush: true);
    return f;
  }

  Map<String, Object?> _decode(List<int> bytes) {
    final doc = jsonDecode(utf8.decode(gzip.decode(bytes)));
    if (doc is! Map || doc['app'] != 'yfmp' || doc['format'] is! int) {
      throw const FormatException('Not a YFMP backup');
    }
    if ((doc['format'] as int) > formatVersion) throw const FormatException('Backup from a newer YFMP');
    return doc.cast();
  }

  BackupPreview preview(List<int> bytes) {
    final doc = _decode(bytes);
    final tables = (doc['tables']! as Map).cast<String, Object?>();
    return BackupPreview(doc['format']! as int, DateTime.fromMillisecondsSinceEpoch(doc['createdAt']! as int), {for (final e in tables.entries) e.key: (e.value! as List).length});
  }

  /// Merge (default) keeps newer local rows; replace wipes synced tables first.
  Future<int> restore(List<int> bytes, {bool replace = false}) async {
    final doc = _decode(bytes);
    final tables = (doc['tables']! as Map).cast<String, Object?>();
    var applied = 0;
    await db.transaction(() async {
      if (replace) {
        for (final t in AppDatabase.syncedTables) {
          await db.customStatement('DELETE FROM "$t"');
        }
      }
      for (final t in AppDatabase.syncedTables) {
        for (final r in (tables[t] as List<Object?>?) ?? const []) {
          if (await db.mergeRow(t, (r! as Map).cast())) applied++;
        }
      }
    });
    await coversDir.create(recursive: true);
    for (final e in ((doc['covers'] as Map?) ?? const {}).cast<String, String>().entries) {
      if (e.key.contains('/') || e.key.contains('..')) continue;
      await File('${coversDir.path}/${e.key}').writeAsBytes(base64Decode(e.value));
    }
    Log.i('backup', 'restored $applied rows');
    return applied;
  }

  /// Desktop weekly backup into [folder], keeping the newest 4.
  Future<void> autoBackup(Directory folder) async {
    final last = int.tryParse(await db.kvGet('auto_backup_at') ?? '') ?? 0;
    if (DateTime.now().millisecondsSinceEpoch - last < 7 * 86400000 || !folder.existsSync()) return;
    await writeTo(folder);
    await db.kvSet('auto_backup_at', '${DateTime.now().millisecondsSinceEpoch}');
    final old = folder.listSync().whereType<File>().where((f) => f.path.endsWith('.yfmp')).toList()..sort((a, b) => b.path.compareTo(a.path));
    for (final f in old.skip(4)) {
      await f.delete();
    }
  }
}
