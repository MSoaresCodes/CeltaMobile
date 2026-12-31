import 'package:celta_inventario/features/sale_request/presentation/pages/insert_update/products/components/components.dart';
import 'package:celta_inventario/features/sale_request/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductsPage extends ConsumerWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = ref.watch(saleRequestArgsProvider).productSearchKey;
    return Column(
      children: [
        SearchProducts(searchKey: key),
        Expanded(child: ProductsList(searchKey: key)),
      ],
    );
  }
}
