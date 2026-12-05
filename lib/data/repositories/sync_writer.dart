import 'dart:async';
import 'dart:convert';

import '../../engine/sync/hlc.dart';
import '../db/database.dart';

/// Stamps every write to a synced table with an HLC + device id and, while
/// sync is on, queues it in the outbox (spec 07). Repositories call
/// [stamp] before writing and [enqueue] after.
class SyncWriter {
  SyncWriter(this.db, this.deviceId) : hlc = Hlc(deviceId);

  final AppDatabase db;
  final String deviceId;
  final Hlc hlc;
  bool enabled = false;
  final _changes = StreamController<String>.broadcast();

  /// Emits table names after local changes (the sync engine debounces).
  Stream<String> get changes => _changes.stream;

  ({String hlc, String device}) stamp() => (hlc: hlc.tick(), device: deviceId);

  Future<void> enqueue(String table, String rowId, Map<String, Object?> row) async {
    if (!enabled) return;
    await db
        .into(db.outbox)
        .insert(OutboxCompanion.insert(tableName_: table, rowId: rowId, payloadJson: jsonEncode(row), hlc: row['hlc']! as String, enqueuedAt: DateTime.now().millisecondsSinceEpoch));
    _changes.add(table);
  }
}
