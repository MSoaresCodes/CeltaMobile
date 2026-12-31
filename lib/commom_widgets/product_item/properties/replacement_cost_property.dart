import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ReplacementCostProperty extends StatelessWidget {
  final ProductItemWidget widget;
  const ReplacementCostProperty(this.widget, {super.key});

  @override
  Widget build(BuildContext context) {
    final cost = widget.product.ReplacementCost;
    if (cost == null || cost == -1) return const SizedBox.shrink();

    return TitleAndSubTitle(
      title: context.l10n.replacementCostPrefix,
      subTitle: cost,
      subTitleIsPrice: true,
    );
  }
}
