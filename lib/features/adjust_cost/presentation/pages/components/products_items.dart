import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_cost/presentation/pages/components/components.dart';
import 'package:flutter/material.dart';

class ProductsItems extends StatelessWidget {
  final SearchProductKey searchKey;
  const ProductsItems({super.key, required this.searchKey});

  @override
  Widget build(BuildContext context) {
    return PaginatedProductList(
      searchKey: searchKey,
      itemBuilder: (_, product) => ProductItem(
        key: ValueKey(product.rowKey),
        product: product,
        searchKey: searchKey,
      ),
    );
  }
}
