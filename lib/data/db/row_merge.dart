import 'package:drift/drift.dart';

import 'database.dart';

/// Generic raw-row access for synced tables, shared by sync and backup.
/// Rows are maps keyed by SQL column name (the Supabase payload shape).
extension RowMerge on AppDatabase {
  TableInfo<Table, Object?> tableNamed(String name) => allTables.firstWhere((t) => t.actualTableName == name);

  List<String> primaryKeyOf(String table) => [for (final c in tableNamed(table).$primaryKey) c.name];

  List<String> columnsOf(String table) => [for (final c in tableNamed(table).$columns) c.name];

  Future<List<Map<String, Object?>>> rawRows(String table) async {
    final rows = await customSelect('SELECT * FROM "$table"', readsFrom: {tableNamed(table)}).get();
    return [for (final r in rows) Map.of(r.data)];
  }

  /// Applies an incoming row if its HLC is newer than the local one (and
  /// no newer local change is still waiting in the outbox). Returns true
  /// when the row was written.
  Future<bool> mergeRow(String table, Map<String, Object?> incoming) async {
    final info = tableNamed(table);
    final pk = primaryKeyOf(table);
    final cols = columnsOf(table).toSet();
    final where = pk.map((c) => '"$c" = ?').join(' AND ');
    final keyVals = [for (final c in pk) Variable<Object>(incoming[c])];
    final local = await customSelect('SELECT hlc FROM "$table" WHERE $where', variables: keyVals).getSingleOrNull();
    final inHlc = incoming['hlc'] as String? ?? '';
    if (local != null && inHlc.compareTo(local.read<String>('hlc')) <= 0) return false;
    if (pk.length == 1) {
      final pending = await customSelect(
        'SELECT hlc FROM outbox WHERE table_name = ? AND row_id = ? ORDER BY hlc DESC LIMIT 1',
        variables: [Variable<String>(table), Variable<String>('${incoming[pk.first]}')],
      ).getSingleOrNull();
      if (pending != null && pending.read<String>('hlc').compareTo(inHlc) > 0) return false;
    }
    final values = <String, Expression<Object>>{
      for (final e in incoming.entries)
        if (cols.contains(e.key)) e.key: Variable<Object>(_toSql(e.value)),
    };
    await into(info).insert(RawValuesInsertable(values), mode: InsertMode.insertOrReplace);
    return true;
  }

  static Object? _toSql(Object? v) => switch (v) {
    final bool b => b ? 1 : 0,
    final double d when d == d.roundToDouble() && d.abs() < 1e15 => d,
    _ => v,
  };
}

/// SQLite returns booleans as 0/1; Supabase wants real booleans.
Map<String, Object?> rowForRemote(AppDatabase db, String table, Map<String, Object?> raw) {
  final info = db.tableNamed(table);
  return {for (final c in info.$columns) c.name: c.type == DriftSqlType.bool && raw[c.name] is int ? raw[c.name] == 1 : raw[c.name]};
}
