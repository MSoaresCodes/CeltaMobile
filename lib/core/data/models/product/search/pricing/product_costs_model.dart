import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductCostsModel extends ProductCostsEntity {
  const ProductCostsModel({
    super.operationalCost,
    super.replacementCost,
    super.replacementCostMidle,
    super.liquidCost,
    super.liquidCostMidle,
    super.realCost,
    super.realLiquidCost,
    super.fiscalCost,
    super.fiscalLiquidCost,
  });
  factory ProductCostsModel.fromEntity(ProductCostsEntity value) =>
      ProductCostsModel(
        operationalCost: value.operationalCost,
        replacementCost: value.replacementCost,
        replacementCostMidle: value.replacementCostMidle,
        liquidCost: value.liquidCost,
        liquidCostMidle: value.liquidCostMidle,
        realCost: value.realCost,
        realLiquidCost: value.realLiquidCost,
        fiscalCost: value.fiscalCost,
        fiscalLiquidCost: value.fiscalLiquidCost,
      );
  ProductCostsEntity toEntity() => ProductCostsEntity(
    operationalCost: operationalCost,
    replacementCost: replacementCost,
    replacementCostMidle: replacementCostMidle,
    liquidCost: liquidCost,
    liquidCostMidle: liquidCostMidle,
    realCost: realCost,
    realLiquidCost: realLiquidCost,
    fiscalCost: fiscalCost,
    fiscalLiquidCost: fiscalLiquidCost,
  );
  factory ProductCostsModel.fromJson(Map json) => ProductCostsModel(
    operationalCost: (json['operationalCost'] as num?)?.toDouble(),
    replacementCost: (json['replacementCost'] as num?)?.toDouble(),
    replacementCostMidle: (json['replacementCostMidle'] as num?)?.toDouble(),
    liquidCost: (json['liquidCost'] as num?)?.toDouble(),
    liquidCostMidle: (json['liquidCostMidle'] as num?)?.toDouble(),
    realCost: (json['realCost'] as num?)?.toDouble(),
    realLiquidCost: (json['realLiquidCost'] as num?)?.toDouble(),
    fiscalCost: (json['fiscalCost'] as num?)?.toDouble(),
    fiscalLiquidCost: (json['fiscalLiquidCost'] as num?)?.toDouble(),
  );
  Map toJson() => {
    'operationalCost': ?operationalCost,
    'replacementCost': ?replacementCost,
    'replacementCostMidle': ?replacementCostMidle,
    'liquidCost': ?liquidCost,
    'liquidCostMidle': ?liquidCostMidle,
    'realCost': ?realCost,
    'realLiquidCost': ?realLiquidCost,
    'fiscalCost': ?fiscalCost,
    'fiscalLiquidCost': ?fiscalLiquidCost,
  };
}
