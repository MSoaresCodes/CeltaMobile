import 'package:equatable/equatable.dart';

class ProductCostsEntity extends Equatable {
  final double? operationalCost;
  final double? replacementCost;
  final double? replacementCostMidle;
  final double? liquidCost;
  final double? liquidCostMidle;
  final double? realCost;
  final double? realLiquidCost;
  final double? fiscalCost;
  final double? fiscalLiquidCost;
  const ProductCostsEntity({
    this.operationalCost,
    this.replacementCost,
    this.replacementCostMidle,
    this.liquidCost,
    this.liquidCostMidle,
    this.realCost,
    this.realLiquidCost,
    this.fiscalCost,
    this.fiscalLiquidCost,
  });
  @override
  List<Object?> get props => [
    operationalCost,
    replacementCost,
    replacementCostMidle,
    liquidCost,
    liquidCostMidle,
    realCost,
    realLiquidCost,
    fiscalCost,
    fiscalLiquidCost,
  ];
}
