import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class SaleMovementProductModel extends SaleMovementProductEntity {
  const SaleMovementProductModel._({
    required super.id,
    required super.quantity,
    required super.unitValue,
    required super.isCancelled,
    required super.unitValueLiquid,
    required super.repositionCost,
    required super.liquidCost,
    required super.totalBrute,
    required super.totalLiquid,
    required super.totalDiscounts,
    required super.productPackingId,
    required super.product,
  });

  factory SaleMovementProductModel.fromJson(Map json) =>
      SaleMovementProductModel._(
        id: json['id'] as int?,
        quantity: (json['quantity'] as num?)?.toDouble(),
        unitValue: (json['unitValue'] as num?)?.toDouble(),
        isCancelled: json['isCancelled'] as bool?,
        unitValueLiquid: (json['unitValueLiquid'] as num?)?.toDouble(),
        repositionCost: (json['repositionCost'] as num?)?.toDouble(),
        liquidCost: (json['liquidCost'] as num?)?.toDouble(),
        totalBrute: (json['totalBrute'] as num?)?.toDouble(),
        totalLiquid: (json['totalLiquid'] as num?)?.toDouble(),
        totalDiscounts: (json['totalDiscounts'] as num?)?.toDouble(),
        productPackingId: json['productPackingId'] as int?,
        product: json['product'] == null
            ? null
            : SaleMovementProductProductModel.fromJson(json['product'] as Map),
      );

  factory SaleMovementProductModel.fromEntity(
    SaleMovementProductEntity entity,
  ) => SaleMovementProductModel._(
    id: entity.id,
    quantity: entity.quantity,
    unitValue: entity.unitValue,
    isCancelled: entity.isCancelled,
    unitValueLiquid: entity.unitValueLiquid,
    repositionCost: entity.repositionCost,
    liquidCost: entity.liquidCost,
    totalBrute: entity.totalBrute,
    totalLiquid: entity.totalLiquid,
    totalDiscounts: entity.totalDiscounts,
    productPackingId: entity.productPackingId,
    product: entity.product == null
        ? null
        : SaleMovementProductProductModel.fromEntity(entity.product!),
  );

  SaleMovementProductEntity toEntity() => SaleMovementProductEntity(
    id: id,
    quantity: quantity,
    unitValue: unitValue,
    isCancelled: isCancelled,
    unitValueLiquid: unitValueLiquid,
    repositionCost: repositionCost,
    liquidCost: liquidCost,
    totalBrute: totalBrute,
    totalLiquid: totalLiquid,
    totalDiscounts: totalDiscounts,
    productPackingId: productPackingId,
    product: product == null
        ? null
        : (product as SaleMovementProductProductModel).toEntity(),
  );

  Map toJson() => {
    'id': id,
    'quantity': quantity,
    'unitValue': unitValue,
    'isCancelled': isCancelled,
    'unitValueLiquid': unitValueLiquid,
    'repositionCost': repositionCost,
    'liquidCost': liquidCost,
    'totalBrute': totalBrute,
    'totalLiquid': totalLiquid,
    'totalDiscounts': totalDiscounts,
    'productPackingId': productPackingId,
    'product': (product as SaleMovementProductProductModel?)?.toJson(),
  };
}
