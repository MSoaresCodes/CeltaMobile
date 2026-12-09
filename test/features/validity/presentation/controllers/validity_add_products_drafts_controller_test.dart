import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
import 'package:celta_inventario/localization/localization.dart';
import 'package:celta_inventario/localization/providers.dart';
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
    container = ProviderContainer.test(
      overrides: [
        appLocalizationsProvider.overrideWithValue(defaultLocalizations),
      ],
    );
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

  final duplicateError = (false, defaultLocalizations.validityDuplicateRows);

  test('blocks duplicate additions by calendar day and numeric quantity', () {
    final draft = makeDraft('1');
    controller.addRow(first, draft);

    expect(
      controller.addRow(
        first,
        makeDraft(
          '1,000',
        ).copyWith(date: draft.date!.add(const Duration(hours: 8))),
      ),
      duplicateError,
    );
    expect(controller.addRow(first, makeDraft('2')), (true, null));
    expect(controller.addRow(first, makeDraft('1', days: 1)), (true, null));
    expect(controller.addRow(otherPacking, makeDraft('1')), (true, null));
    expect(controller.addRow(second, makeDraft('1')), (true, null));
    expect(container.read(provider).rows, hasLength(5));
  });

  test('rejects staged edits that match a row outside the edited rows', () {
    controller.addRow(first, makeDraft('1'));
    controller.addRow(first, makeDraft('2'));
    final rows = container.read(provider).rows;

    expect(
      controller.updateDraftRows(
        [rows.last],
        [rows.last.draft.copyWith(quantityText: '1')],
      ),
      duplicateError,
    );
    expect(container.read(provider).rows, same(rows));
  });

  test('rejects invalid group edits and can remove an entire group', () {
    controller.addRow(first, makeDraft('1'));
    final row = container.read(provider).rows.single;
    expect(controller.updateDraftRows([row], [makeDraft('0')]), (false, null));
    expect(container.read(provider).rows.single, row);
    expect(controller.updateDraftRows([row], []), (true, null));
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
        controller.updateDraftRows(initial.take(2).toList(), [
          initial.first.draft.copyWith(quantityText: '5,250'),
        ]),
        (true, null),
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
    expect(controller.addRow(first, ValidityRowDraft(null)), (false, null));
    expect(controller.addRow(first, makeDraft('1', days: -1)), (false, null));
    expect(controller.addRow(first, makeDraft('0')), (false, null));
    expect(container.read(provider).rows, isEmpty);
  });
}
