import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/pages/components/components.dart';
import 'package:celta_inventario/features/adjust_sale_price/providers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdjustSalePriceProductsPage extends ConsumerWidget {
  final int enterpriseCode;
  const AdjustSalePriceProductsPage({super.key, required this.enterpriseCode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    //preload before accessing adjust sale price, where it will be used
    ref.watch(adjustSalePriceCatalogProvider(enterpriseCode));
    final searchKey = SearchProductKey(
      enterpriseCode,
      BsRoutine.adjustSalePrice,
      Modules.adjustPrice,
    );
    return BaseScaffold(
      isScrollable: false,
      padding: const EdgeInsets.fromLTRB(Sizes.p8, 0, Sizes.p8, Sizes.p8),
      appBar: BaseAppBar(
        title: context.l10n.priceAdjustmentProducts,
        selectedEnterpriseCode: enterpriseCode,
      ),
      body: Column(
        children: [
          SearchProduct(searchKey: searchKey),
          gapH8,
          Expanded(child: ProductsItems(searchKey: searchKey)),
        ],
      ),
    );
  }
}
