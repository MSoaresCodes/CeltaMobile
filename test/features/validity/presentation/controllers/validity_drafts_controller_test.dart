import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

import '../../domain/entities/entities.dart';

void main() {
  final record = ValidityEntityFactory.makeRecord();
  final provider = validityDraftsControllerProvider(
    record.enterpriseCode,
    record.productCode,
    record.productPackingCode,
  );
  late ProviderContainer container;
  late ValidityDraftsController controller;

  setUp(() {
    container = ProviderContainer.test();
    container.listen(provider, (_, _) {});
    controller = container.read(provider.notifier);
  });

  test('opens drafts scoped to the enterprise, product and packing', () {
    controller.open([record]);

    expect(container.read(provider)!.rows.single.original, record);
    expect(container.read(provider)!.rows.single.isChanged, isFalse);
    expect(
      container.read(
        validityDraftsControllerProvider(
          record.enterpriseCode + 1,
          record.productCode,
          record.productPackingCode,
        ),
      ),
      isNull,
    );
    expect(
      container.read(
        validityDraftsControllerProvider(
          record.enterpriseCode,
          record.productCode,
          record.productPackingCode + 1,
        ),
      ),
      isNull,
    );
  });

  test('adds a blank row without changing existing drafts', () {
    controller.open([record]);
    final original = container.read(provider)!.rows.single;
    controller.addRow();

    final rows = container.read(provider)!.rows;
    expect(rows, hasLength(2));
    expect(rows.first, same(original));
    expect(rows.last.original, isNull);
    expect(rows.last.date, isNull);
  });

  test(
    'updates only the targeted row and leaves previous snapshots intact',
    () {
      controller.open([record]);
      controller.addRow();
      final before = container.read(provider)!.rows;
      controller.updateRow(0, before.first.copyWith(notes: 'Recounted'));

      final after = container.read(provider)!.rows;
      expect(after.first.notes, 'Recounted');
      expect(before.first.notes, record.observations);
      expect(after.last, same(before.last));
    },
  );

  test('validates dates only on changed rows', () {
    final date = ValidityEntityFactory.makeDate();
    final today = DateTime(date.year, date.month, date.day);
    controller.open([record]);
    expect(controller.hasInvalidDates(today), isFalse);

    controller.addRow();
    expect(controller.hasInvalidDates(today), isTrue);

    final draft = container.read(provider)!.rows.last;
    controller.updateRow(1, draft.copyWith(date: today));
    expect(controller.hasInvalidDates(today), isFalse);
  });

  test('closes the editor and discards unsaved rows', () {
    controller.open([record]);
    controller.addRow();
    controller.close();
    expect(container.read(provider), isNull);

    controller.open([record]);
    expect(container.read(provider)!.rows, hasLength(1));
  });

  test('only removing a saved row stages a deletion and close clears it', () {
    controller.open([record]);
    controller.addRow();
    controller.removeRow(1);
    expect(container.read(provider)!.deletedCodes, isEmpty);

    controller.removeRow(0);
    expect(container.read(provider)!.rows, isEmpty);
    expect(container.read(provider)!.deletedCodes, {record.code});

    controller.close();
    controller.open([record]);
    expect(container.read(provider)!.deletedCodes, isEmpty);
  });
}
