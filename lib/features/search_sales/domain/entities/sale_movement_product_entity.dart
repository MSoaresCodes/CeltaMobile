import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class SaleMovementProductEntity extends Equatable {
  final int? id;
  final double? quantity;
  final double? unitValue;
  final bool? isCancelled;
  final double? unitValueLiquid;
  final double? repositionCost;
  final double? liquidCost;
  final double? totalBrute;
  final double? totalLiquid;
  final double? totalDiscounts;
  final int? productPackingId;
  final SaleMovementProductProductEntity? product;

  const SaleMovementProductEntity({
    required this.id,
    required this.quantity,
    required this.unitValue,
    required this.isCancelled,
    required this.unitValueLiquid,
    required this.repositionCost,
    required this.liquidCost,
    required this.totalBrute,
    required this.totalLiquid,
    required this.totalDiscounts,
    required this.productPackingId,
    required this.product,
  });

  @override
  List<Object?> get props => [
    id,
    quantity,
    unitValue,
    isCancelled,
    unitValueLiquid,
    repositionCost,
    liquidCost,
    totalBrute,
    totalLiquid,
    totalDiscounts,
    productPackingId,
    product,
  ];
}
