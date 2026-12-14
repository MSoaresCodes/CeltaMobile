import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class SaleMovementFinalizationEntity extends Equatable {
  final int? id;
  final double? value;
  final int? quantityOfPortions;
  final DateTime? dateOfExpiration;
  final SaleMovementFinalizationFinalizationEntity? finalization;

  const SaleMovementFinalizationEntity({
    required this.id,
    required this.value,
    required this.quantityOfPortions,
    required this.dateOfExpiration,
    required this.finalization,
  });

  @override
  List<Object?> get props => [
    id,
    value,
    quantityOfPortions,
    dateOfExpiration,
    finalization,
  ];
}
