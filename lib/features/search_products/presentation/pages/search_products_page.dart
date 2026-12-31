import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/features/search_products/presentation/pages/components/components.dart';
import 'package:celta_inventario/features/settings/presentation/controllers/controllers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class SearchProductsPage extends HookConsumerWidget {
  final int enterpriseCode;
  const SearchProductsPage({super.key, required this.enterpriseCode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final input = useTextEditingController();
    final key = SearchProductKey(
      enterpriseCode,
      BsRoutine.priceConference,
      Modules.searchProducts,
    );
    final provider = paginatedProductSearchControllerProvider(key);
    final settings = ref.watch(appSettingsStateControllerProvider);

    void search(int? packingCode) {
      final criteria = ProductSearchParams(
        enterpriseIds: [enterpriseCode],
        routine: key.routine,
        searchValue: packingCode?.toString() ?? input.text,
        searchType: packingCode != null
            ? SearchType.exactProductPackingCode
            : settings.value?.searchPreference.searchType ?? SearchType.dynamic,
      );
      ref.read(provider.notifier).search(criteria);
    }

    return BaseScaffold(
      isScrollable: false,
      padding: const EdgeInsets.fromLTRB(Sizes.p8, 0, Sizes.p8, Sizes.p8),
      appBar: BaseAppBar(
        title: context.l10n.coreModulesSearchProducts,
        selectedEnterpriseCode: enterpriseCode,
      ),
      body: Column(
        children: [
          BaseSearchProducts(
            paginated: true,
            searchValueController: input,
            searchProductKey: key,
            isLoading: settings.isLoading,
            searchProducts: search,
          ),
          gapH8,
          Expanded(
            child: PaginatedProductList(
              searchKey: key,
              itemBuilder: (_, product) => ProductItem(
                key: ValueKey(product.rowKey),
                product: product,
                searchKey: key,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
