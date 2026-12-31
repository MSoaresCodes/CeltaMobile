import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductSummaryModel extends ProductSummaryEntity {
  const ProductSummaryModel({
    required super.identity,
    required super.permissions,
    required super.rowKey,
    required super.name,
    super.eligibleDetails,
    super.enterpriseName,
    super.plu,
    super.classCode,
    super.packingCode,
    super.packing,
    super.packingQuantity,
    super.eans,
    super.balanceLabelType,
    super.balanceLabelQuantity,
    super.pendantPrintLabel,
    super.value,
    super.currentStock,
    super.saleStock,
    super.retailPracticedPrice,
    super.wholePracticedPrice,
    super.minimumWholeQuantity,
    super.replacementCost,
    super.liquidCost,
    super.actionPrices,
    super.inventory,
    super.goodsReceiving,
    super.competingPrices,
    super.adjustment,
  });
  factory ProductSummaryModel.fromEntity(ProductSummaryEntity value) =>
      ProductSummaryModel(
        identity: value.identity,
        permissions: value.permissions,
        rowKey: value.rowKey,
        name: value.name,
        eligibleDetails: value.eligibleDetails,
        enterpriseName: value.enterpriseName,
        plu: value.plu,
        classCode: value.classCode,
        packingCode: value.packingCode,
        packing: value.packing,
        packingQuantity: value.packingQuantity,
        eans: value.eans,
        balanceLabelType: value.balanceLabelType,
        balanceLabelQuantity: value.balanceLabelQuantity,
        pendantPrintLabel: value.pendantPrintLabel,
        value: value.value,
        currentStock: value.currentStock,
        saleStock: value.saleStock,
        retailPracticedPrice: value.retailPracticedPrice,
        wholePracticedPrice: value.wholePracticedPrice,
        minimumWholeQuantity: value.minimumWholeQuantity,
        replacementCost: value.replacementCost,
        liquidCost: value.liquidCost,
        actionPrices: value.actionPrices,
        inventory: value.inventory,
        goodsReceiving: value.goodsReceiving,
        competingPrices: value.competingPrices,
        adjustment: value.adjustment,
      );
  ProductSummaryEntity toEntity() => ProductSummaryEntity(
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
    pendantPrintLabel: pendantPrintLabel,
    value: value,
    currentStock: currentStock,
    saleStock: saleStock,
    retailPracticedPrice: retailPracticedPrice,
    wholePracticedPrice: wholePracticedPrice,
    minimumWholeQuantity: minimumWholeQuantity,
    replacementCost: replacementCost,
    liquidCost: liquidCost,
    actionPrices: actionPrices,
    inventory: inventory,
    goodsReceiving: goodsReceiving,
    competingPrices: competingPrices,
    adjustment: adjustment,
  );

  factory ProductSummaryModel.fromJson(Map json) {
    final access = ProductSearchPermissionsModel.fromJson(
      json['permissions'] ?? const {},
    ).toEntity();
    final eligible = json['eligibleDetails'] as Map?;
    return ProductSummaryModel(
      identity: ProductIdentityModel.fromJson(json).toEntity(),
      permissions: access,
      rowKey: json['rowKey'],
      name: json['name'],
      eligibleDetails: eligible == null
          ? null
          : ProductDetailAvailabilityModel.fromJson(eligible).toEntity(),
      eans: (json['eaNs'] as List?)?.cast<String>().toList(growable: false),
      enterpriseName: json['enterpriseName'],
      plu: json['plu'],
      classCode: json['classCode'],
      packingCode: json['packingCode'],
      packing: json['packing'],
      packingQuantity: (json['packingQuantity'] as num?)?.toDouble(),
      balanceLabelType: json['balanceLabelType'],
      pendantPrintLabel: json['pendantPrintLabel'],
      balanceLabelQuantity: (json['balanceLabelQuantity'] as num?)?.toDouble(),
      value: (json['value'] as num?)?.toDouble(),
      currentStock: (json['currentStock'] as num?)?.toDouble(),
      saleStock: (json['saleStock'] as num?)?.toDouble(),
      retailPracticedPrice: (json['retailPracticedPrice'] as num?)?.toDouble(),
      wholePracticedPrice: (json['wholePracticedPrice'] as num?)?.toDouble(),
      minimumWholeQuantity: (json['minimumWholeQuantity'] as num?)?.toDouble(),
      replacementCost: (json['replacementCost'] as num?)?.toDouble(),
      liquidCost: (json['liquidCost'] as num?)?.toDouble(),
      actionPrices: (json['actionPrices'] as List?)
          ?.map(
            (row) => ProductActionPriceModel.fromJson(row as Map).toEntity(),
          )
          .toList(growable: false),
      inventory: json['inventory'] == null
          ? null
          : ProductInventoryModel.fromJson(json['inventory']).toEntity(),
      goodsReceiving: json['goodsReceiving'] == null
          ? null
          : ProductReceivingModel.fromJson(json['goodsReceiving']).toEntity(),
      competingPrices: json['competingPrices'] == null
          ? null
          : ProductCompetingPricesModel.fromJson(
              json['competingPrices'],
            ).toEntity(),
      adjustment: json['adjustment'] == null
          ? null
          : ProductPriceAdjustmentModel.fromJson(json['adjustment']).toEntity(),
    );
  }
  Map toJson() => {
    ...ProductIdentityModel.fromEntity(identity).toJson(),
    'permissions': ProductSearchPermissionsModel.fromEntity(
      permissions,
    ).toJson(),
    'rowKey': rowKey,
    'name': name,
    'eaNs': ?eans,
    if (eligibleDetails != null)
      'eligibleDetails': ProductDetailAvailabilityModel.fromEntity(
        eligibleDetails!,
      ).toJson(),
    'enterpriseName': ?enterpriseName,
    'plu': ?plu,
    'classCode': ?classCode,
    'packingCode': ?packingCode,
    'packing': ?packing,
    'packingQuantity': ?packingQuantity,
    'balanceLabelType': ?balanceLabelType,
    'balanceLabelQuantity': ?balanceLabelQuantity,
    'pendantPrintLabel': ?pendantPrintLabel,
    'value': ?value,
    'currentStock': ?currentStock,
    'saleStock': ?saleStock,
    'retailPracticedPrice': ?retailPracticedPrice,
    'wholePracticedPrice': ?wholePracticedPrice,
    'minimumWholeQuantity': ?minimumWholeQuantity,
    'replacementCost': ?replacementCost,
    'liquidCost': ?liquidCost,
    'actionPrices': ?actionPrices
        ?.map((price) => ProductActionPriceModel.fromEntity(price).toJson())
        .toList(),
    if (inventory != null)
      'inventory': ProductInventoryModel.fromEntity(inventory!).toJson(),
    if (goodsReceiving != null)
      'goodsReceiving': ProductReceivingModel.fromEntity(
        goodsReceiving!,
      ).toJson(),
    if (competingPrices != null)
      'competingPrices': ProductCompetingPricesModel.fromEntity(
        competingPrices!,
      ).toJson(),
    if (adjustment != null)
      'adjustment': ProductPriceAdjustmentModel.fromEntity(
        adjustment!,
      ).toJson(),
  };
}
