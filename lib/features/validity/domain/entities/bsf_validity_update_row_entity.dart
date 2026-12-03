import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class BSFValidityUpdateRowEntity extends Equatable {
  final int code;
  final ValidityDate validityDate;
  final double quantity;
  final String? observations;

  const BSFValidityUpdateRowEntity({
    required this.code,
    required this.validityDate,
    required this.quantity,
    this.observations,
  });

  bool isValidFor(ValidityDate today) =>
      code > 0 &&
      validityDate.compareTo(today) >= 0 &&
      quantity.isFinite &&
      quantity > 0;

  @override
  List<Object?> get props => [code, validityDate, quantity, observations];
}
