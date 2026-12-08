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

  void selectDraftRow(ValidityStagedRow? row) {
    if (row != null && !state.rows.contains(row)) return;
    state = ValidityAddProductsDraftState(
      rows: state.rows,
      selected: row == state.selected ? null : row,
    );
  }

  bool addRow(ProductEntity product, ValidityRowDraft draft) {
    if (!draft.isValidFor(brasiliaToday())) return false;
    final replacing = state.selected;

    final staged = ValidityStagedRow(product, draft);
    state = ValidityAddProductsDraftState(
      rows: [
        for (final row in state.rows)
          if (row == replacing) staged else row,
        if (replacing == null) staged,
      ],
    );
    return true;
  }

  void remove(ValidityStagedRow removed) {
    state = ValidityAddProductsDraftState(
      rows: state.rows.where((row) => row != removed),
      selected: state.selected == removed ? null : state.selected,
    );
  }
}
