import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final fixed in [false, true]) {
    testWidgets(
      'shows one indicator per tappable row with fixFirstColumn=$fixed',
      (tester) async {
        final tapped = <String>[];
        Future<void> pumpTable({ValueChanged<String>? onTapRow}) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: ScrollableTable<String>(
                  items: const ['001', '002'],
                  fixFirstColumn: fixed,
                  onTapRow: onTapRow,
                  columns: [
                    const ScrollableTableColumnSpec(
                      headerTitle: 'Document',
                      minWidth: 120,
                      cellBuilder: Text.new,
                    ),
                    ScrollableTableColumnSpec(
                      headerTitle: 'Status',
                      minWidth: 120,
                      cellBuilder: (_) => const Text('Billed'),
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        final indicators = find.byIcon(Icons.touch_app);
        await pumpTable(onTapRow: tapped.add);
        expect(indicators, findsNWidgets(2));
        await tester.tapAt(tester.getCenter(indicators.first));
        expect(tapped, ['001']);

        await pumpTable();
        expect(indicators, findsNothing);
      },
    );
  }
}
