import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ProductDetailAddresses extends StatelessWidget {
  final String? address;
  final List<ProductAssociatedStockEntity> associated;
  final bool showStocks;

  const ProductDetailAddresses({
    super.key,
    required this.address,
    required this.associated,
    required this.showStocks,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (address?.trim().isNotEmpty == true)
        TitleAndSubTitle(
          title: context.l10n.selectedCompanyAddress,
          subTitle: address,
        ),
      for (final stock in associated) ...[
        TitleAndSubTitle(
          title: stock.enterprise,
          subTitle: stock.storageAreaAddress?.join(', '),
        ),
        if (showStocks)
          TitleAndSubTitle(
            title: context.l10n.availableForSale,
            subTitle: stock.stockBalanceForSale,
          ),
      ],
    ],
  );
}
