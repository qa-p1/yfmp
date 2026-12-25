import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/features/common/menus.dart';

final _n = Provider((_) => 7);

void main() {
  testWidgets('what a menu does still works when the row it came from is gone', (t) async {
    final shown = ValueNotifier(true);
    late Lasting on;
    late WidgetRef row;
    await t.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (_, _, _) => MaterialApp(
            home: ValueListenableBuilder(
              valueListenable: shown,
              builder: (_, on_, _) => on_
                  ? Consumer(
                      builder: (c, ref, _) {
                        row = ref;
                        on = Lasting(c, ref);
                        return const Text('row');
                      },
                    )
                  : const Text('another list'),
            ),
          ),
        ),
      ),
    );
    expect(on.ref.read(_n), 7);
    expect(on.ref, same(row));
    shown.value = false;
    await t.pump();
    expect(() => row.read(_n), throwsA(anything));
    expect(on.page.mounted, isTrue);
    expect(on.ref.read(_n), 7);
    expect(Navigator.of(on.page).mounted, isTrue);
  });
}
