import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class BSFValidityUpdateRowEntity extends Equatable {
  final int code;
  final DateTime validityDate;
  final double quantity;
  final String? observations;

  const BSFValidityUpdateRowEntity({
    required this.code,
    required this.validityDate,
    required this.quantity,
    this.observations,
  });

  bool isValidFor([DateTime? today]) {
    final referenceDay = today ?? brasiliaToday();
    return code > 0 &&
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
  List<Object?> get props => [code, validityDate, quantity, observations];
}
