import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/logging/log.dart';
import '../../data/db/database.dart';
import '../../data/db/row_merge.dart';
import '../../data/repositories/sync_writer.dart';
import 'secure_store.dart';

enum SyncPhase { off, idle, syncing, offline, paused, auth, schemaOld, limit }

class SyncStatus {
  const SyncStatus(this.phase, {this.lastSyncAt, this.message, this.email});
  final SyncPhase phase;
  final DateTime? lastSyncAt;
  final String? message;
  final String? email;
  bool get enabled => phase != SyncPhase.off;
}

class SyncEvent {
  const SyncEvent(this.at, this.pushed, this.pulled, [this.error]);
  final DateTime at;
  final int pushed;
  final int pulled;
  final String? error;
}

/// Pairing payload: `yfmp://pair?v=1&u=<url>&k=<key>` (spec 07 §4).
class PairCode {
  const PairCode(this.url, this.key);
  final String url;
  final String key;

  String get uri => Uri(scheme: 'yfmp', host: 'pair', queryParameters: {'v': '1', 'u': url, 'k': key}).toString();
  String get text => base64Url.encode(utf8.encode(uri)).replaceAll('=', '');

  /// Strictly validates a scanned/pasted code.
  static PairCode? parse(String raw) {
    var s = raw.trim();
    if (!s.startsWith('yfmp://')) {
      try {
        s = utf8.decode(base64Url.decode(base64Url.normalize(s)));
      } on Object {
        return null;
      }
    }
    final u = Uri.tryParse(s);
    if (u == null || u.scheme != 'yfmp' || u.host != 'pair' || u.queryParameters['v'] != '1') return null;
    final url = u.queryParameters['u'] ?? '';
    final key = u.queryParameters['k'] ?? '';
    if (!RegExp(r'^https://[a-z0-9]{20}\.supabase\.co$').hasMatch(url)) return null;
    if (!RegExp(r'^(sb_publishable_[A-Za-z0-9_-]{10,}|eyJ[A-Za-z0-9_.-]{40,})$').hasMatch(key)) return null;
    return PairCode(url, key);
  }
}

/// Outbox push + cursor pull against the user's own Supabase (spec 07 §5).
class SyncEngine {
  SyncEngine({required this.db, required this.writer, required this.store, required this.deviceId, this.onPulled});

  final AppDatabase db;
  final SyncWriter writer;
  final SecureStore store;
  final String deviceId;

  /// Called with the set of tables that received rows.
  final void Function(Set<String> tables)? onPulled;

  static const minSchema = 1;
  static const maxSchema = 1;

  SupabaseClient? _client;
  SupabaseClient? get client => _client;
  final _status = StreamController<SyncStatus>.broadcast();
  SyncStatus _current = const SyncStatus(SyncPhase.off);
  SyncStatus get status => _current;
  Stream<SyncStatus> get statuses => _status.stream;
  final events = <SyncEvent>[];
  final _eventsCtrl = StreamController<void>.broadcast();
  Stream<void> get eventsChanged => _eventsCtrl.stream;

  Timer? _debounce;
  Timer? _periodic;
  Timer? _retry;
  StreamSubscription<String>? _changesSub;
  bool _running = false;
  bool _again = false;
  int _backoff = 0;
  void Function()? onPushed;

  /// Called when a session that could not be restored offline works again.
  void Function()? onSignedIn;

  /// The saved session while there was no internet to renew it with.
  String? _waiting;

  void _set(SyncStatus s) {
    _current = s;
    _status.add(s);
  }

  Future<PairCode?> pairCode() async {
    final url = await store.read('sb_url');
    final key = await store.read('sb_key');
    return url == null || key == null ? null : PairCode(url, key);
  }

  String? get userId => _client?.auth.currentUser?.id;

  /// Restores a saved session on launch. No-op when sync was never set up.
  Future<void> start() async {
    final url = await store.read('sb_url');
    final key = await store.read('sb_key');
    final session = await store.read('sb_session');
    if (url == null || key == null || session == null) return;
    _client = _makeClient(url, key);
    // What you change from now on has to reach the other devices, also when
    // it takes a while until the session is back.
    writer.enabled = true;
    await _restore(session);
  }

  Future<void> _restore(String session, {bool late = false}) async {
    final c = _client;
    if (c == null || _running) return;
    _running = true;
    _waiting = null;
    _retry?.cancel();
    _set(SyncStatus(SyncPhase.syncing, lastSyncAt: _current.lastSyncAt));
    try {
      await c.auth.recoverSession(session);
    } on Object catch (e) {
      Log.w('sync', 'session restore failed', e);
      if (!identical(c, _client)) return;
      // No internet says nothing about the session. It used to ask for a new
      // sign-in, and stopped syncing until the next start.
      if (e is AuthRetryableFetchException || e is SocketException || e is TimeoutException) {
        _waiting = session;
        _set(SyncStatus(SyncPhase.offline, lastSyncAt: _current.lastSyncAt, message: '$e', email: await store.read('sb_email')));
        _retry = Timer(const Duration(seconds: 30), () => unawaited(_restore(session, late: true)));
        return;
      }
      writer.enabled = false;
      _set(SyncStatus(SyncPhase.auth, message: 'Sign in again to keep syncing.', email: await store.read('sb_email')));
      return;
    } finally {
      _running = false;
    }
    if (!identical(c, _client)) return;
    await _enable();
    if (late) onSignedIn?.call();
  }

  SupabaseClient _makeClient(String url, String key) {
    final c = SupabaseClient(url, key, authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit));
    c.auth.onAuthStateChange.listen((s) async {
      final sess = s.session;
      if (sess != null) await store.write('sb_session', jsonEncode(sess.toJson()));
      // Whoever asked for the session gets the error too.
    }, onError: (Object e) => Log.d('sync', 'auth: $e'));
    return c;
  }

  /// Signs up (first device) or in (other devices), then runs the first sync.
  Future<void> connect({required String url, required String key, required String email, required String password, bool signUp = false}) async {
    final c = _makeClient(url, key);
    final res = signUp ? await c.auth.signUp(email: email, password: password) : await c.auth.signInWithPassword(email: email, password: password);
    if (res.session == null) throw const AuthException('No session');
    _client = c;
    await store.write('sb_url', url);
    await store.write('sb_key', key);
    await store.write('sb_email', email);
    await store.write('sb_session', jsonEncode(res.session!.toJson()));
    await _enable(firstSync: true);
  }

  Future<void> _enable({bool firstSync = false}) async {
    writer.enabled = true;
    if (firstSync) await _seedOutbox();
    _changesSub ??= writer.changes.listen((_) => schedule());
    _periodic ??= Timer.periodic(const Duration(minutes: 5), (_) => unawaited(syncNow()));
    _set(const SyncStatus(SyncPhase.idle));
    unawaited(syncNow());
  }

  /// First sync: push everything local (merge, never deletes).
  Future<void> _seedOutbox() async {
    for (final t in AppDatabase.syncedTables) {
      final pk = db.primaryKeyOf(t).first;
      for (final r in await db.rawRows(t)) {
        if ((r['hlc'] as String? ?? '').isEmpty) continue;
        await db
            .into(db.outbox)
            .insert(OutboxCompanion.insert(tableName_: t, rowId: '${r[pk]}', payloadJson: jsonEncode(r), hlc: r['hlc']! as String, enqueuedAt: DateTime.now().millisecondsSinceEpoch));
      }
    }
  }

  /// Debounced push 1.5 s after the last change.
  void schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1500), () => unawaited(syncNow()));
  }

  Future<void> syncNow() async {
    if (_client == null || !writer.enabled) return;
    if (_waiting case final session?) return _restore(session, late: true);
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    _set(SyncStatus(SyncPhase.syncing, lastSyncAt: _current.lastSyncAt));
    var pushed = 0;
    var pulled = 0;
    try {
      if (!await _schemaOk()) return;
      pushed = await _push();
      pulled = await _pull();
      _backoff = 0;
      final now = DateTime.now();
      await db.kvSet('sync_last_at', '${now.millisecondsSinceEpoch}');
      _set(SyncStatus(SyncPhase.idle, lastSyncAt: now));
      _log(SyncEvent(now, pushed, pulled));
      if (pushed > 0) onPushed?.call();
    } on Object catch (e) {
      final msg = '$e';
      final phase = switch (msg) {
        _ when e is AuthException || msg.contains('JWT') => SyncPhase.auth,
        _ when msg.contains('429') || msg.contains('quota') => SyncPhase.limit,
        _ when msg.contains('paus') || msg.contains('503') || msg.contains('540') => SyncPhase.paused,
        _ => SyncPhase.offline,
      };
      Log.w('sync', 'sync failed', e);
      _set(SyncStatus(phase, lastSyncAt: _current.lastSyncAt, message: msg, email: await store.read('sb_email')));
      _log(SyncEvent(DateTime.now(), pushed, pulled, msg));
      final wait = switch (phase) {
        SyncPhase.paused => const Duration(minutes: 30),
        SyncPhase.limit => const Duration(minutes: 15),
        SyncPhase.auth => null,
        _ => Duration(milliseconds: min(300000, 2000 * pow(2, _backoff++).toInt()) + Random().nextInt(1000)),
      };
      _retry?.cancel();
      if (wait != null) _retry = Timer(wait, () => unawaited(syncNow()));
    } finally {
      _running = false;
      if (_again) {
        _again = false;
        unawaited(syncNow());
      }
    }
  }

  void _log(SyncEvent e) {
    events.insert(0, e);
    if (events.length > 10) events.removeLast();
    _eventsCtrl.add(null);
  }

  Future<bool> _schemaOk() async {
    final rows = await _client!.from('yfmp_meta').select().eq('key', 'schema_version');
    final v = rows.isEmpty ? 0 : int.tryParse('${rows.first['value']}') ?? 0;
    if (v < minSchema) {
      _set(SyncStatus(SyncPhase.schemaOld, lastSyncAt: _current.lastSyncAt, message: 'Your sync database needs a quick update.'));
      return false;
    }
    return true;
  }

  Future<int> _push() async {
    var total = 0;
    while (true) {
      final batch =
          await (db.select(db.outbox)
                ..orderBy([(o) => OrderingTerm.asc(o.seq)])
                ..limit(1000))
              .get();
      if (batch.isEmpty) return total;
      final byTable = <String, Map<String, (int, Map<String, Object?>)>>{};
      for (final o in batch) {
        // Keep only the newest payload per row.
        byTable.putIfAbsent(o.tableName_, () => {})[o.rowId] = (o.seq, (jsonDecode(o.payloadJson) as Map).cast());
      }
      for (final t in AppDatabase.syncedTables) {
        final rows = byTable[t];
        if (rows == null) continue;
        final pk = db.primaryKeyOf(t).join(',');
        final list = rows.values.map((e) => rowForRemote(db, t, e.$2)).toList();
        for (var i = 0; i < list.length; i += 200) {
          await _client!.from('yfmp_$t').upsert(list.sublist(i, min(i + 200, list.length)), onConflict: 'user_id,$pk');
        }
        total += list.length;
      }
      final maxSeq = batch.last.seq;
      await (db.delete(db.outbox)..where((o) => o.seq.isSmallerOrEqualValue(maxSeq))).go();
    }
  }

  Future<int> _pull() async {
    var total = 0;
    final touched = <String>{};
    for (final t in AppDatabase.syncedTables) {
      final state = await (db.select(db.syncState)..where((s) => s.tableName_.equals(t))).getSingleOrNull();
      var cursor = state?.cursor ?? 0;
      while (true) {
        final rows = await _client!.from('yfmp_$t').select().gt('server_seq', max(0, cursor - 100)).order('server_seq').limit(500);
        if (rows.isEmpty) break;
        var maxSeq = cursor;
        await db.transaction(() async {
          for (final r in rows) {
            final m = Map<String, Object?>.of(r)..remove('user_id');
            final seq = (m.remove('server_seq')! as num).toInt();
            maxSeq = max(maxSeq, seq);
            final hlc = m['hlc'] as String?;
            if (hlc != null && hlc.isNotEmpty) writer.hlc.observe(hlc);
            if (await db.mergeRow(t, m)) {
              total++;
              touched.add(t);
            }
          }
        });
        final advanced = maxSeq > cursor;
        cursor = maxSeq;
        await db.into(db.syncState).insertOnConflictUpdate(SyncStateRow(tableName_: t, cursor: cursor, lastPullAt: DateTime.now().millisecondsSinceEpoch));
        if (rows.length < 500 || !advanced) break;
      }
    }
    if (touched.isNotEmpty) onPulled?.call(touched);
    return total;
  }

  /// Signs out on this device; keeps the local library.
  Future<void> signOut({bool everywhere = false}) async {
    try {
      await _client?.auth.signOut(scope: everywhere ? SignOutScope.global : SignOutScope.local);
    } on Object catch (e) {
      Log.w('sync', 'sign out failed', e);
    }
    await _disable();
  }

  Future<void> _disable() async {
    writer.enabled = false;
    _waiting = null;
    _periodic?.cancel();
    _periodic = null;
    _retry?.cancel();
    await _changesSub?.cancel();
    _changesSub = null;
    await _client?.dispose();
    _client = null;
    for (final k in ['sb_url', 'sb_key', 'sb_session']) {
      await store.write(k, null);
    }
    await db.delete(db.outbox).go();
    await db.delete(db.syncState).go();
    _set(const SyncStatus(SyncPhase.off));
  }

  /// Deletes every yfmp_* row for this user; local data stays.
  Future<void> deleteCloudData() async {
    final uid = userId;
    if (uid == null) return;
    for (final t in AppDatabase.syncedTables.reversed) {
      await _client!.from('yfmp_$t').delete().eq('user_id', uid);
    }
    await db.delete(db.syncState).go();
  }
}
