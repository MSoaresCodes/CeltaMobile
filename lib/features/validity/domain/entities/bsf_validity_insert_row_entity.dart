import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class BSFValidityInsertRowEntity extends Equatable {
  final int productCode;
  final int productPackingCode;
  final DateTime validityDate;
  final double quantity;
  final String? observations;

  const BSFValidityInsertRowEntity({
    required this.productCode,
    required this.productPackingCode,
    required this.validityDate,
    required this.quantity,
    this.observations,
  });

  bool isValidFor([DateTime? today]) {
    final referenceDay = today ?? brasiliaToday();
    return productCode > 0 &&
        productPackingCode > 0 &&
        !DateTime.utc(
          validityDate.year,
          validityDate.month,
          validityDate.day,
        ).isBefore(
          DateTime.utc(referenceDay.year, referenceDay.month, referenceDay.day),
        ) &&
        quantity.isFinite &&
        quantity > 0;
  }

  @override
  List<Object?> get props => [
    productCode,
    productPackingCode,
    validityDate,
    quantity,
    observations,
  ];
}
