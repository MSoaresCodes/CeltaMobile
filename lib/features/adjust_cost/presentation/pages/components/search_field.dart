import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/features/adjust_cost/presentation/pages/components/components.dart';
import 'package:celta_inventario/features/settings/presentation/controllers/controllers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class SearchField extends HookConsumerWidget {
  final SearchProductKey searchKey;
  const SearchField({super.key, required this.searchKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final input = useTextEditingController(keys: [searchKey]);
    final settings = ref.watch(appSettingsStateControllerProvider);
    return BaseSearchProducts(
      paginated: true,
      isLoading: settings.isLoading,
      searchValueController: input,
      searchProductKey: searchKey,
      searchProducts: (packingCode) {
        final criteria = ProductSearchParams(
          enterpriseIds: [searchKey.enterpriseCode],
          routine: searchKey.routine,
          searchValue: packingCode?.toString() ?? input.text,
          searchType: packingCode != null
              ? SearchType.exactProductPackingCode
              : settings.value?.searchPreference.searchType ??
                    SearchType.dynamic,
          displayOptions: ProductItem.displayOptions,
        );
        ref
            .read(paginatedProductSearchControllerProvider(searchKey).notifier)
            .search(criteria);
      },
    );
  }
}
