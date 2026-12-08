import 'package:celta_inventario/features/validity/presentation/models/models.dart';

class ValidityAddProductsDraftState {
  ValidityAddProductsDraftState({
    Iterable<ValidityStagedRow> rows = const [],
    this.selected,
  }) : rows = List.unmodifiable(rows);

  final List<ValidityStagedRow> rows;
  final ValidityStagedRow? selected;
  bool get hasPendingChanges => rows.isNotEmpty;
}
