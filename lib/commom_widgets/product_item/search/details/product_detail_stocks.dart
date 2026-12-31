import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:flutter/material.dart';

class ProductDetailStocks extends StatelessWidget {
  final List<ProductStockEntity> stocks;
  const ProductDetailStocks({super.key, required this.stocks});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final stock in stocks)
        TitleAndSubTitle(
          title: '${stock.enterprise} · ${stock.stockName}',
          subTitle: stock.stockQuantity,
        ),
    ],
  );
}
