import 'dart:convert';

/// InnerTube client identity (port of ANM `transport.py` configs).
/// Values can be overridden by `config/innertube.json` (spec 05 §4.3).
class YtClient {
  const YtClient({required this.name, required this.version, required this.id, required this.userAgent, this.osName, this.osVersion, this.deviceMake, this.deviceModel, this.androidSdk});

  final String name;
  final String version;
  final String id;
  final String userAgent;
  final String? osName;
  final String? osVersion;
  final String? deviceMake;
  final String? deviceModel;
  final int? androidSdk;

  YtClient copyWith({String? version, String? userAgent, String? osVersion, int? androidSdk}) => YtClient(
    name: name,
    version: version ?? this.version,
    id: id,
    userAgent: userAgent ?? this.userAgent,
    osName: osName,
    osVersion: osVersion ?? this.osVersion,
    deviceMake: deviceMake,
    deviceModel: deviceModel,
    androidSdk: androidSdk ?? this.androidSdk,
  );

  Map<String, Object?> context({required String gl, required String hl, String? visitorData}) => {
    'clientName': name,
    'clientVersion': version,
    'gl': gl,
    'hl': hl,
    if (osName != null) 'osName': osName,
    if (osVersion != null) 'osVersion': osVersion,
    if (deviceMake != null) 'deviceMake': deviceMake,
    if (deviceModel != null) 'deviceModel': deviceModel,
    if (androidSdk != null) 'androidSdkVersion': androidSdk,
    'visitorData': ?visitorData,
  };
}

const webUserAgent = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:140.0) Gecko/20100101 Firefox/140.0';

/// Player clients YFMP knows how to use. Only clients that hand out plain
/// (unciphered) stream URLs belong here: YFMP has no JS signature solver.
///
/// VISIONOS is first because, as of Dec 2026, its URLs serve every byte
/// range without a PO token. IOS and ANDROID_VR URLs answer the first
/// ~1 MiB and then return 403, so they are fallbacks only; the resolver
/// probes several byte ranges before trusting any URL.
const _defaultPlayers = <String, YtClient>{
  'VISIONOS': YtClient(
    name: 'VISIONOS',
    version: '0.1',
    id: '101',
    userAgent: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Safari/605.1.15',
    osName: 'visionOS',
    osVersion: '1.3.21O771',
    deviceMake: 'Apple',
    deviceModel: 'RealityDevice14,1',
  ),
  'IOS': YtClient(
    name: 'IOS',
    version: '21.03.1',
    id: '5',
    userAgent: 'com.google.ios.youtube/21.03.1 (iPhone16,2; U; CPU iOS 18_2 like Mac OS X;)',
    osVersion: '18.2.22C152',
    deviceMake: 'Apple',
    deviceModel: 'iPhone16,2',
  ),
  'ANDROID_VR': YtClient(
    name: 'ANDROID_VR',
    version: '1.65.10',
    id: '28',
    userAgent: 'com.google.android.apps.youtube.vr.oculus/1.65.10 (Linux; U; Android 12L; eureka-user Build/SQ3A.220605.009.A1) gzip',
    osName: 'Android',
    osVersion: '12L',
    deviceMake: 'Oculus',
    deviceModel: 'Quest 3',
    androidSdk: 32,
  ),
};

/// Bundled defaults, kept in step with `config/innertube.json`.
class YtClients {
  const YtClients({required this.webRemix, this.players = _defaultPlayers, this.playerOrder = const ['VISIONOS', 'IOS', 'ANDROID_VR']});

  final YtClient webRemix;
  final Map<String, YtClient> players;
  final List<String> playerOrder;

  static const defaults = YtClients(
    webRemix: YtClient(name: 'WEB_REMIX', version: '1.20261130.07.00', id: '67', userAgent: webUserAgent),
  );

  /// Remote config schema this build understands. Older documents (schema 1
  /// listed IOS and ANDROID first, both broken now) are ignored.
  static const schema = 2;

  List<YtClient> get playerClients => [
    for (final n in playerOrder)
      if (players[n] case final c?) c,
  ];

  YtClients copyWith({YtClient? webRemix, Map<String, YtClient>? players, List<String>? playerOrder}) =>
      YtClients(webRemix: webRemix ?? this.webRemix, players: players ?? this.players, playerOrder: playerOrder ?? this.playerOrder);

  /// Applies a remote config document. Invalid input returns `this`
  /// unchanged: the remote file may only change identifiers, never URLs.
  YtClients applyRemote(String jsonText) {
    try {
      final doc = jsonDecode(jsonText);
      if (doc is! Map || doc['schema'] != schema) return this;
      final clients = doc['clients'];
      if (clients is! Map) return this;
      YtClient patch(YtClient base, Object? raw) {
        if (raw is! Map) return base;
        String? str(String k) {
          final v = raw[k];
          if (v is! String || v.isEmpty || v.length > 200) return null;
          return v;
        }

        final version = str('version');
        if (version != null && !RegExp(r'^[0-9.]+$').hasMatch(version)) return base;
        final sdk = raw['sdk'];
        return base.copyWith(version: version, userAgent: str('userAgent'), osVersion: str('osVersion'), androidSdk: sdk is int && sdk > 0 && sdk < 100 ? sdk : null);
      }

      final order = doc['playerClientsOrder'];
      final validOrder = order is List && order.isNotEmpty && order.every(players.containsKey) ? order.cast<String>() : playerOrder;
      return YtClients(
        webRemix: patch(webRemix, clients['WEB_REMIX']),
        players: {for (final e in players.entries) e.key: patch(e.value, clients[e.key])},
        playerOrder: validOrder,
      );
    } on FormatException {
      return this;
    }
  }
}
