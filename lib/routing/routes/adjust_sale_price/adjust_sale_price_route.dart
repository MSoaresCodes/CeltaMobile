import 'package:celta_inventario/features/adjust_sale_price/presentation/pages/pages.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

RouteBase adjustSalePrice() => GoRoute(
  path: ':plu/adjust-sale-price',
  name: Routes.adjustSalePrice.name,
  builder: (context, state) {
    final enterpriseCode = state.pathParameters['enterpriseCode']!;
    final plu = state.pathParameters['plu']!;

    final packing = state.uri.queryParameters['productPackingCode'];
    return AdjustSalePricePage(
      key: ValueKey(state.uri),
      plu: plu,
      enterpriseCode: int.parse(enterpriseCode),
      productPackingCode: packing == null ? null : int.tryParse(packing) ?? 0,
    );
  },
);
