import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../mocks/mocks.dart';

void main() {
  final first = EntityFactory.makeProductEntity(
    productCode: 1,
    productPackingCode: 2,
  );
  final otherPacking = first.copyWith(ProductPackingCode: 3);
  final second = EntityFactory.makeProductEntity(
    productCode: 4,
    productPackingCode: 5,
  );
  final provider = validityAddProductsDraftsControllerProvider(42);
  late ProviderContainer container;
  late ValidityAddProductsDraftsController controller;

  setUp(() {
    container = ProviderContainer.test();
    container.listen(provider, (_, _) {});
    controller = container.read(provider.notifier);
  });

  ValidityRowDraft makeDraft(String quantity, {int days = 0}) =>
      ValidityRowDraft(null).copyWith(
        quantityText: quantity,
        date: brasiliaToday().add(Duration(days: days)),
      );

  test('keeps added rows isolated by enterprise', () {
    controller.addRow(first, makeDraft('1'));
    final otherEditor = validityAddProductsDraftsControllerProvider(43);

    expect(container.read(otherEditor).rows, isEmpty);
    expect(container.read(provider).rows.single.product, first);
  });

  test('rejects invalid group edits and can remove an entire group', () {
    controller.addRow(first, makeDraft('1'));
    final row = container.read(provider).rows.single;
    expect(controller.saveGroup([row], [makeDraft('0')]), isFalse);
    expect(container.read(provider).rows.single, row);
    expect(controller.saveGroup([row], []), isTrue);
    expect(container.read(provider).rows, isEmpty);
  });

  test(
    'adds rows for multiple products and packings and saves group edits by ID',
    () {
      controller.addRow(first, makeDraft('1,125'));
      controller.addRow(first, makeDraft('2', days: 1));
      controller.addRow(otherPacking, makeDraft('3'));
      controller.addRow(second, makeDraft('4'));

      final initial = container.read(provider).rows.toList();
      expect(initial.map((row) => row.product.ProductPackingCode), [
        2,
        2,
        3,
        5,
      ]);
      expect(initial.map((row) => row.draft.id).toSet(), hasLength(4));
      expect(
        controller.saveGroup(initial.take(2).toList(), [
          initial.first.draft.copyWith(quantityText: '5,250'),
        ]),
        isTrue,
      );
      expect(
        container.read(provider).rows.first.draft.id,
        initial.first.draft.id,
      );
      expect(container.read(provider).rows.first.draft.quantity, 5.25);

      expect(container.read(provider).rows.map((row) => row.draft.quantity), [
        5.25,
        3,
        4,
      ]);

      expect(container.read(provider).hasPendingChanges, isTrue);
    },
  );

  test('rejects missing dates, expired dates, and nonpositive quantities', () {
    expect(controller.addRow(first, ValidityRowDraft(null)), isFalse);
    expect(controller.addRow(first, makeDraft('1', days: -1)), isFalse);
    expect(controller.addRow(first, makeDraft('0')), isFalse);
    expect(container.read(provider).rows, isEmpty);
  });
}
