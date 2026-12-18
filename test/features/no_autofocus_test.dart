import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The keyboard never opens by itself: no text field takes focus on its
/// own. The desktop command palette and the shortcuts focus node are the
/// exceptions, because they only exist after a key press on a computer.
void main() {
  test('no text field in the app grabs focus by itself', () {
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart') || f.path.endsWith('shortcuts.dart')) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (lines[i].contains('autofocus: true')) offenders.add('${f.path}:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });

  test('opening Search does not focus the field', () {
    final src = File('lib/features/search/search_page.dart').readAsStringSync();
    expect(src.contains('addPostFrameCallback((_) => _focusField())'), isFalse);
  });
}
