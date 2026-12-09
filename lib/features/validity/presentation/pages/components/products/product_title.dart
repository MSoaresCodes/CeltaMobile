import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ValidityProductTitle extends StatelessWidget {
  const ValidityProductTitle({
    super.key,
    required this.plu,
    required this.name,
    required this.packing,
    this.totalQuantities,
  });
  final String plu;
  final String name;
  final String packing;
  final double? totalQuantities;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      runSpacing: Sizes.p8,
      spacing: Sizes.p8,
      alignment: WrapAlignment.spaceBetween,
      children: [
        BaseRichText(
          texts: [
            if (plu.isNotEmpty)
              BaseText.title("[$plu] ", color: context.theme.primaryColor),
            BaseText.title(name),
            if (packing.isNotEmpty)
              BaseText.title(
                ' ($packing)',
                color: context.theme.colorScheme.secondary,
              ),
          ],
        ),
        if (totalQuantities case final total?)
          BaseText.title(
            "${total.toString().toBrl(3, true)} ${context.l10n.quantityShort.toLowerCase()}",
            color: context.theme.primaryColor,
          ),
      ],
    );
  }
}
