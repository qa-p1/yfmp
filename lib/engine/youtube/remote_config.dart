import 'package:http/http.dart' as http;

import '../../core/logging/log.dart';
import '../../data/db/database.dart';
import 'clients.dart';
import 'transport.dart';

/// Fetches `config/innertube.json` from the repo at most every 12 h
/// (spec 05 §4.3). Data-only: it can change client identifiers, never URLs.
class RemoteConfig {
  RemoteConfig(this.db, this.it, {http.Client? client}) : _http = client ?? http.Client();

  final AppDatabase db;
  final InnerTube it;
  final http.Client _http;
  static final Uri url = Uri.parse('https://raw.githubusercontent.com/qa-p1/yfmp/main/config/innertube.json');

  /// Applies the cached copy (instant, offline-safe).
  Future<void> applyCached() async {
    final cached = await db.kvGet('innertube_config');
    if (cached != null) it.clients = YtClients.defaults.applyRemote(cached);
  }

  Future<void> refresh() async {
    final last = int.tryParse(await db.kvGet('innertube_config_at') ?? '') ?? 0;
    if (DateTime.now().millisecondsSinceEpoch - last < 12 * 3600 * 1000) return;
    try {
      final res = await _http.get(url).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200 || res.body.length > 16 * 1024) return;
      final applied = YtClients.defaults.applyRemote(res.body);
      if (identical(applied, YtClients.defaults)) {
        Log.w('config', 'remote innertube config ignored (invalid)');
        return;
      }
      it.clients = applied;
      await db.kvSet('innertube_config', res.body);
      await db.kvSet('innertube_config_at', '${DateTime.now().millisecondsSinceEpoch}');
    } on Object catch (e) {
      Log.i('config', 'remote config fetch failed: $e');
    }
  }
}
