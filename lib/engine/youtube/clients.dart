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

/// Bundled defaults, kept in step with `config/innertube.json`.
class YtClients {
  const YtClients({required this.webRemix, required this.ios, required this.android, this.playerOrder = const ['IOS', 'ANDROID']});

  final YtClient webRemix;
  final YtClient ios;
  final YtClient android;
  final List<String> playerOrder;

  static const defaults = YtClients(
    webRemix: YtClient(name: 'WEB_REMIX', version: '1.20260213.01.00', id: '67', userAgent: webUserAgent),
    ios: YtClient(
      name: 'IOS',
      version: '21.03.1',
      id: '5',
      userAgent: 'com.google.ios.youtube/21.03.1 (iPhone16,2; U; CPU iOS 18_2 like Mac OS X;)',
      osVersion: '18.2.22C152',
      deviceMake: 'Apple',
      deviceModel: 'iPhone16,2',
    ),
    android: YtClient(name: 'ANDROID', version: '21.03.38', id: '3', userAgent: 'com.google.android.youtube/21.03.38 (Linux; U; Android 14) gzip', osName: 'Android', osVersion: '14', androidSdk: 34),
  );

  List<YtClient> get playerClients => [
    for (final n in playerOrder)
      if (n == 'IOS') ios else if (n == 'ANDROID') android,
  ];

  /// Applies a remote config document. Invalid input returns `this`
  /// unchanged: the remote file may only change identifiers, never URLs.
  YtClients applyRemote(String jsonText) {
    try {
      final doc = jsonDecode(jsonText);
      if (doc is! Map || doc['schema'] != 1) return this;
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
      final validOrder = order is List && order.isNotEmpty && order.every((e) => e == 'IOS' || e == 'ANDROID') ? order.cast<String>() : playerOrder;
      return YtClients(webRemix: patch(webRemix, clients['WEB_REMIX']), ios: patch(ios, clients['IOS']), android: patch(android, clients['ANDROID']), playerOrder: validOrder);
    } on FormatException {
      return this;
    }
  }
}
