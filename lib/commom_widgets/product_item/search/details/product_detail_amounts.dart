import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:flutter/material.dart';

class ProductDetailAmounts extends StatelessWidget {
  final Map<String, double?> values;
  final bool percentage;
  const ProductDetailAmounts({
    super.key,
    required this.values,
    this.percentage = false,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final entry in values.entries)
        if (entry.value != null)
          TitleAndSubTitle(
            title: entry.key,
            subTitle: entry.value,
            subTitleIsPrice: !percentage,
            subTitleIsPercentage: percentage,
          ),
    ],
  );
}
