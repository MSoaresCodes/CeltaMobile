import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ValidityProductTitle extends StatelessWidget {
  const ValidityProductTitle({
    super.key,
    required this.plu,
    required this.name,
    required this.packing,
  });
  final String plu;
  final String name;
  final String packing;

  @override
  Widget build(BuildContext context) {
    return BaseRichText(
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
    );
  }
}
