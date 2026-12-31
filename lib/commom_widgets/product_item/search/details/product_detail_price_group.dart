import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ProductDetailPriceGroup extends StatelessWidget {
  final String title;
  final double? practiced, sale, offer, minimum, suggested, quantity;
  const ProductDetailPriceGroup({
    super.key,
    required this.title,
    this.practiced,
    this.sale,
    this.offer,
    this.minimum,
    this.suggested,
    this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BaseText.titleMedium(title),
        ProductDetailAmounts(
          values: {
            text.practicedPrice: practiced,
            text.price: sale,
            text.offerPrice: offer,
            text.minimumPrice: minimum,
            text.suggestedPrice: suggested,
          },
        ),
        if (quantity != null)
          TitleAndSubTitle(
            title: text.minimumWholesaleQuantity,
            subTitle: quantity,
          ),
      ],
    );
  }
}
