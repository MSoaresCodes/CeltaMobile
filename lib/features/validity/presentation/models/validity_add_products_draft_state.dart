import 'package:celta_inventario/features/validity/presentation/models/models.dart';

class ValidityAddProductsDraftState {
  ValidityAddProductsDraftState({Iterable<ValidityStagedRow> rows = const []})
    : rows = List.unmodifiable(rows);

  final List<ValidityStagedRow> rows;
  bool get hasPendingChanges => rows.isNotEmpty;
}
