import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/app/providers.dart';

void main() {
  test('changing the same setting twice in a row notifies twice', () async {
    final changes = StreamController<String>.broadcast();
    final container = ProviderContainer(overrides: [settingsTickProvider.overrideWith((ref) => settingsTicks(changes.stream))]);
    addTearDown(container.dispose);
    var told = 0;
    container.listen(settingsTickProvider, (_, _) => told++);
    await pumpEventQueue();
    told = 0;
    for (var i = 0; i < 3; i++) {
      changes.add('theme_mode');
      await pumpEventQueue();
    }
    expect(told, 3);
  });
}
