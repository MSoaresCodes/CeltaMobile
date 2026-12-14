import 'package:equatable/equatable.dart';

class SaleMovementProductProductEntity extends Equatable {
  final int? id;
  final String? plu;
  final String? name;
  final String? packingAbbreviation;
  final double? packingQuantity;

  const SaleMovementProductProductEntity({
    required this.id,
    required this.plu,
    required this.name,
    required this.packingAbbreviation,
    required this.packingQuantity,
  });

  @override
  List<Object?> get props => [
    id,
    plu,
    name,
    packingAbbreviation,
    packingQuantity,
  ];
}
