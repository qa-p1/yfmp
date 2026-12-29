import 'dart:io';

final _mobile = RegExp(r'^(v4-)?(pdp_ip|rmnet|ccmni|ccinet|seth|wwan)');
final _fixed = RegExp(r'^(en\d|eth|s?wlan|wl[po]|ap\d)');

/// Whether mobile data is the only network that is up, told by the
/// [names] of the interfaces with an address. Not sure counts as no.
bool onlyMobileData(Iterable<String> names) => names.any(_mobile.hasMatch) && !names.any(_fixed.hasMatch);

/// Whether this phone plays over mobile data now. Always false on desktop.
Future<bool> onMobileData() async {
  if (!Platform.isAndroid && !Platform.isIOS) return false;
  try {
    return onlyMobileData([for (final i in await NetworkInterface.list()) i.name]);
  } on Object {
    return false;
  }
}
