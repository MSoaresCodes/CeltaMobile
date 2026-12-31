import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart';
import 'package:celta_inventario/features/sale_request/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/sale_request/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ProductsList extends HookConsumerWidget {
  final SearchProductKey searchKey;
  const ProductsList({super.key, required this.searchKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (started, products) = ref.watch(
      paginatedProductSearchControllerProvider(
        searchKey,
      ).select((s) => (s.criteria != null, s.products)),
    );
    final (cartItems, requestType) = ref.watch(
      insertUpdateStateControllerProvider.select(
        (s) => (s.value?.products, s.value?.requestType),
      ),
    );
    // Reuse the converted packings when only the cart quantities change.
    final lines = useMemoized(
      () => products
          .map((p) => p.toBSFProductItemEntity())
          .toList(growable: false),
      [products],
    );
    final previews = useMemoized(() {
      final items = ref
          .read(insertUpdateStateControllerProvider.notifier)
          .previewSearchProducts(
            cartItems: cartItems,
            template: requestType,
            products: lines,
          );
      return {
        for (final (i, product) in products.indexed) product.rowKey: items[i],
      };
    }, [lines, cartItems, requestType]);
    if (!started) {
      return Center(
        child: BaseText(context.l10n.searchForAProductToGetStarted),
      );
    }
    return PaginatedProductList(
      searchKey: searchKey,
      itemBuilder: (_, product) => BSFProductItemSummary(
        key: ValueKey(product.rowKey),
        summary: product,
        item: previews[product.rowKey]!,
        heroPrefix: 'products',
        showInfoButton: true,
        showStock: true,
      ),
    );
  }
}
