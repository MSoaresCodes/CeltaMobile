import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/routing/routes.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProductsItems extends StatelessWidget {
  final SearchProductKey searchKey;
  const ProductsItems({super.key, required this.searchKey});

  @override
  Widget build(BuildContext context) {
    return PaginatedProductList(
      searchKey: searchKey,
      itemBuilder: (context, product) {
        final plu = product.plu;
        final canEdit =
            plu != null &&
            plu.isNotEmpty &&
            product.identity.enterpriseCode == searchKey.enterpriseCode;
        void edit() {
          if (!canEdit) return;
          context.goNamed(
            Routes.adjustSalePrice.name,
            pathParameters: {
              'enterpriseCode': searchKey.enterpriseCode.toString(),
              'plu': plu,
            },
            queryParameters: {
              'productPackingCode': product.identity.productPackingCode
                  .toString(),
            },
          );
        }

        return ProductSummaryCard(
          key: ValueKey(product.rowKey),
          product: product,
          searchKey: searchKey,
          onTap: canEdit ? edit : null,
          trailing: canEdit
              ? SelectedIconIndicator(
                  selected: false,
                  onTap: edit,
                  editIcon: const PlatformIcon(
                    cupertinoIcon: CupertinoIcons.pencil,
                    materialIcon: Icons.edit,
                  ),
                )
              : null,
        );
      },
    );
  }
}
