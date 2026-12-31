import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

/// A selectable result. Detail collections are only loaded on demand.
class ProductSummaryEntity extends Equatable {
  final ProductIdentityEntity identity;
  final ProductSearchPermissionsEntity permissions;
  final String rowKey;
  final String name;
  final ProductDetailAvailabilityEntity? eligibleDetails;
  final String? enterpriseName;
  final String? plu;
  final String? packingCode;
  final String? packingQuantity;
  final List<String>? eans;
  final String? balanceLabelType;
  final double? balanceLabelQuantity;
  final bool? pendantPrintLabel;
  final double? value;
  final double? currentStock;
  final double? saleStock;
  final double? retailPracticedPrice;
  final double? wholePracticedPrice;
  final double? minimumWholeQuantity;
  final double? replacementCost;
  final double? liquidCost;
  final List<ProductActionPriceEntity>? actionPrices;
  final ProductInventoryEntity? inventory;
  final ProductReceivingEntity? goodsReceiving;
  final ProductCompetingPricesEntity? competingPrices;
  final ProductPriceAdjustmentEntity? adjustment;
  const ProductSummaryEntity({
    required this.identity,
    required this.permissions,
    required this.rowKey,
    required this.name,
    this.eligibleDetails,
    this.enterpriseName,
    this.plu,
    this.packingCode,
    this.packingQuantity,
    this.eans,
    this.balanceLabelType,
    this.balanceLabelQuantity,
    this.pendantPrintLabel,
    this.value,
    this.currentStock,
    this.saleStock,
    this.retailPracticedPrice,
    this.wholePracticedPrice,
    this.minimumWholeQuantity,
    this.replacementCost,
    this.liquidCost,
    this.actionPrices,
    this.inventory,
    this.goodsReceiving,
    this.competingPrices,
    this.adjustment,
  });
  @override
  List<Object?> get props => [
    identity,
    permissions,
    rowKey,
    name,
    eligibleDetails,
    enterpriseName,
    plu,
    packingCode,
    packingQuantity,
    eans,
    balanceLabelType,
    balanceLabelQuantity,
    pendantPrintLabel,
    value,
    currentStock,
    saleStock,
    retailPracticedPrice,
    wholePracticedPrice,
    minimumWholeQuantity,
    replacementCost,
    liquidCost,
    actionPrices,
    inventory,
    goodsReceiving,
    competingPrices,
    adjustment,
  ];
}
