import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_cost/domain/entity/adjust_cost_parameters_entity.dart';

extension CostAdjustmentProduct on ProductSummaryEntity {
  bool get canAdjustCost =>
      permissions.canViewCosts &&
      identity.productCode != null &&
      replacementCost != null &&
      replacementCost != -1 &&
      liquidCost != null &&
      liquidCost != -1;

  AdjustCostParametersEntity adjustmentFor(double newCost) =>
      AdjustCostParametersEntity(
        ReplacementCost: newCost,
        EnterpriseCode: identity.enterpriseCode,
        ProductCode: identity.productCode!,
        PackingCode: identity.productPackingCode,
        LiquidCost: liquidCost!,
        LastUnitValue: value ?? 0,
        BaseCalcIcmsSubstUnit: 0,
        ValueOfIcmsSubstUnit: 0,
        ValueOfIcmsOwnerUnit: 0,
        FiscalBaseCalcSubstitute: 0,
        ReplacementCostReal: replacementCost!,
        LiquidCostReal: liquidCost!,
        ReplacementCostFiscal: replacementCost!,
        LiquidCostFiscal: liquidCost!,
      );
}
