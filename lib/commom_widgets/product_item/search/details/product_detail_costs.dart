import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ProductDetailCosts extends StatelessWidget {
  final ProductCostsEntity costs;

  const ProductDetailCosts({super.key, required this.costs});
  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    return ProductDetailAmounts(
      values: {
        text.net: costs.liquidCost,
        text.averageNet: costs.liquidCostMidle,
        text.tax: costs.fiscalCost,
        text.netTax: costs.fiscalLiquidCost,
        text.operating: costs.operationalCost,
        text.actual: costs.realCost,
        text.actualNet: costs.realLiquidCost,
        text.replacement: costs.replacementCost,
        text.averageReplacement: costs.replacementCostMidle,
      },
    );
  }
}
