// Layering and hygiene checks run in CI (spec 08 §1).
//
// - lib/engine and lib/data stay free of Flutter UI libraries (spec 05 §3).
// - No print() outside the logger.
// - No TODO without an issue number.
//
// Usage: dart run tool/check_imports.dart   (exit code 1 on violations)
import 'dart:io';

final _ui = RegExp(r'''^import\s+['"]package:(flutter/(material|widgets|cupertino)|material_ui|cupertino_ui)[^'"]*['"]''', multiLine: true);
final _print = RegExp(r'(^|[^\w.])print\(');
final _todo = RegExp(r'\bTODO\b(?!\(#\d+\))');

void main() {
  final problems = <String>[];
  for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
    final path = f.path.replaceAll(r'\', '/');
    if (!path.endsWith('.dart') || path.endsWith('.g.dart')) continue;
    final text = f.readAsStringSync();
    final lines = text.split('\n');
    final layered = path.startsWith('lib/engine/') || path.startsWith('lib/data/');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final code = line.trimLeft();
      if (code.startsWith('//')) {
        if (_todo.hasMatch(code)) problems.add('$path:${i + 1}: TODO needs an issue number, e.g. TODO(#12)');
        continue;
      }
      if (layered && _ui.hasMatch(line)) problems.add('$path:${i + 1}: engine/data must not import Flutter UI libraries');
      if (path != 'lib/core/logging/log.dart' && _print.hasMatch(line)) problems.add('$path:${i + 1}: use Log instead of print');
    }
  }
  if (problems.isEmpty) {
    stdout.writeln('check_imports: OK');
    return;
  }
  problems.forEach(stderr.writeln);
  exitCode = 1;
}
