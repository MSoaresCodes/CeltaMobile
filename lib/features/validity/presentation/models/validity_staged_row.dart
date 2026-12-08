import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';

class ValidityStagedRow {
  const ValidityStagedRow(this.product, this.draft);

  final ProductEntity product;
  final ValidityRowDraft draft;
}
