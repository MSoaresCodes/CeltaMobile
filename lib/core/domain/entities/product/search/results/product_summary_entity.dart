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
  final int? classCode;
  final String? packingCode;
  final String? packing;
  final double? packingQuantity;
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
    this.classCode,
    this.packingCode,
    this.packing,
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
  ProductSummaryEntity copyWith({
    bool? pendantPrintLabel,
    double? replacementCost,
  }) => ProductSummaryEntity(
    identity: identity,
    permissions: permissions,
    rowKey: rowKey,
    name: name,
    eligibleDetails: eligibleDetails,
    enterpriseName: enterpriseName,
    plu: plu,
    classCode: classCode,
    packingCode: packingCode,
    packing: packing,
    packingQuantity: packingQuantity,
    eans: eans,
    balanceLabelType: balanceLabelType,
    balanceLabelQuantity: balanceLabelQuantity,
    pendantPrintLabel: pendantPrintLabel ?? this.pendantPrintLabel,
    value: value,
    currentStock: currentStock,
    saleStock: saleStock,
    retailPracticedPrice: retailPracticedPrice,
    wholePracticedPrice: wholePracticedPrice,
    minimumWholeQuantity: minimumWholeQuantity,
    replacementCost: replacementCost ?? this.replacementCost,
    liquidCost: liquidCost,
    actionPrices: actionPrices,
    inventory: inventory,
    goodsReceiving: goodsReceiving,
    competingPrices: competingPrices,
    adjustment: adjustment,
  );

  @override
  List<Object?> get props => [
    identity,
    permissions,
    rowKey,
    name,
    eligibleDetails,
    enterpriseName,
    plu,
    classCode,
    packingCode,
    packing,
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
