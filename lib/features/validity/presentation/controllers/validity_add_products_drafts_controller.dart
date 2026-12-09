import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'validity_add_products_drafts_controller.g.dart';

@riverpod
class ValidityAddProductsDraftsController
    extends _$ValidityAddProductsDraftsController {
  @override
  ValidityAddProductsDraftState build(int enterpriseCode) =>
      ValidityAddProductsDraftState();

  bool addRow(ProductEntity product, ValidityRowDraft draft) {
    if (!draft.isValidFor(brasiliaToday())) return false;
    state = ValidityAddProductsDraftState(
      rows: [...state.rows, ValidityStagedRow(product, draft)],
    );
    return true;
  }

  bool saveGroup(
    List<ValidityStagedRow> original,
    List<ValidityRowDraft> drafts,
  ) {
    if (original.isEmpty || !original.every(state.rows.contains)) return false;
    final today = brasiliaToday();
    if (drafts.any((draft) => !draft.isValidFor(today))) return false;

    final products = {for (final row in original) row.draft.id: row.product};
    final updates = {
      for (final draft in drafts)
        draft.id: ValidityStagedRow(
          products[draft.id] ?? original.first.product,
          draft,
        ),
    };
    state = ValidityAddProductsDraftState(
      rows: [
        for (final row in state.rows)
          if (products.containsKey(row.draft.id))
            ?updates.remove(row.draft.id)
          else
            row,
        ...updates.values,
      ],
    );
    return true;
  }
}
