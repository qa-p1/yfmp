import 'dart:async';

import 'package:http/http.dart' as http;

/// Online/offline from real reachability (spec 05 §4.4): probed at start,
/// whenever a request fails, and every 30 s while offline.
class Connectivity {
  Connectivity({http.Client? client}) : _http = client ?? http.Client();
  final http.Client _http;
  bool _online = true;
  bool get online => _online;
  final _ctrl = StreamController<bool>.broadcast();
  Stream<bool> get changes => _ctrl.stream;
  Timer? _timer;
  DateTime _lastProbe = DateTime(0);

  Future<void> start() => probe();

  void reportFailure() {
    if (DateTime.now().difference(_lastProbe) > const Duration(seconds: 30)) unawaited(probe());
  }

  Future<bool> probe() async {
    _lastProbe = DateTime.now();
    var ok = false;
    try {
      final res = await _http.head(Uri.parse('https://music.youtube.com/generate_204')).timeout(const Duration(seconds: 6));
      ok = res.statusCode < 500;
    } on Object {
      ok = false;
    }
    _set(ok);
    return ok;
  }

  void _set(bool v) {
    if (v == _online) return;
    _online = v;
    _ctrl.add(v);
    _timer?.cancel();
    if (!v) _timer = Timer.periodic(const Duration(seconds: 30), (_) => unawaited(probe()));
  }
}
