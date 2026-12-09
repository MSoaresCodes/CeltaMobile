import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
import 'package:celta_inventario/localization/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'validity_add_products_drafts_controller.g.dart';

@riverpod
class ValidityAddProductsDraftsController
    extends _$ValidityAddProductsDraftsController {
  @override
  ValidityAddProductsDraftState build(int enterpriseCode) =>
      ValidityAddProductsDraftState();

  (bool, String?) addRow(ProductEntity product, ValidityRowDraft draft) {
    if (!draft.isValidFor(brasiliaToday())) return (false, null);
    final rows = [...state.rows, ValidityStagedRow(product, draft)];
    final error = _validateNoDuplicateRows(rows);
    if (error != null) return (false, error);
    state = ValidityAddProductsDraftState(rows: rows);
    return (true, null);
  }

  (bool, String?) updateDraftRows(
    List<ValidityStagedRow> original,
    List<ValidityRowDraft> drafts,
  ) {
    if (original.isEmpty || !original.every(state.rows.contains)) {
      return (false, null);
    }
    final today = brasiliaToday();
    if (drafts.any((draft) => !draft.isValidFor(today))) return (false, null);

    final products = {for (final row in original) row.draft.id: row.product};
    final updates = {
      for (final draft in drafts)
        draft.id: ValidityStagedRow(
          products[draft.id] ?? original.first.product,
          draft,
        ),
    };
    final rows = [
      for (final row in state.rows)
        if (products.containsKey(row.draft.id))
          ?updates.remove(row.draft.id)
        else
          row,
      ...updates.values,
    ];
    final error = _validateNoDuplicateRows(rows);
    if (error != null) return (false, error);
    state = ValidityAddProductsDraftState(rows: rows);
    return (true, null);
  }

  String? _validateNoDuplicateRows(List<ValidityStagedRow> rows) {
    final seen = <UniqueRowIdentifier>{};
    for (final row in rows) {
      final key = row.draft.uniqueDraftIdentifier;
      if (key != null &&
          !seen.add((
            row.product.ProductCode,
            row.product.ProductPackingCode,
            key,
          ))) {
        return ref.read(appLocalizationsProvider).validityDuplicateRows;
      }
    }
    return null;
  }
}
