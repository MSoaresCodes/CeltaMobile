import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/commom_widgets/search_product/components/components.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class BaseSearchProducts extends HookConsumerWidget {
  final void Function(int? exactProductCode) searchProducts;
  final TextEditingController searchValueController;
  final FocusNode? focusNode;
  final bool? allowEmptySearchValue;
  final bool? isLoading;
  final bool autofocus, paginated;
  final SearchProductKey searchProductKey;

  const BaseSearchProducts({
    super.key,
    required this.searchProducts,
    required this.searchValueController,
    required this.searchProductKey,
    this.focusNode,
    this.allowEmptySearchValue,
    this.isLoading,
    this.autofocus = false,
    this.paginated = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final submitted = useRef<String?>(null);
    void clearSearch() {
      ShallowProductsOverlay.hide();
      searchValueController.clear();
    }

    final bool loading;
    if (paginated) {
      final provider = paginatedProductSearchControllerProvider(
        searchProductKey,
      );
      loading = ref.watch(provider.select((state) => state.loadingPage == 1));
      ref.listen(provider, (previous, next) {
        if (previous?.loadingPage != 1 ||
            next.isLoading ||
            next.error != null) {
          return;
        }
        final text = submitted.value;
        submitted.value = null;
        if (next.page != null && text == searchValueController.text) {
          clearSearch();
        }
      });
    } else {
      final provider = searchProductsStateControllerProvider(searchProductKey);
      loading = ref.watch(provider.select((state) => state.isLoading));
      ref.listen(provider, (p, n) => n.doOnSuccess(p, clearSearch));
    }
    return RepaintBoundary(
      child: SizedBox(
        width: Breakpoint.desktop,
        child: Padding(
          padding: const EdgeInsets.only(top: Sizes.p4),
          child: SearchField(
            isLoading: loading || isLoading == true,
            autofocus: autofocus,
            searchProductKey: searchProductKey,
            searchValueController: searchValueController,
            focusNode: focusNode,
            searchProducts: (packingCode) {
              if (paginated) submitted.value = searchValueController.text;
              searchProducts(packingCode);
            },
            allowEmptySearchValue: allowEmptySearchValue,
          ),
        ),
      ),
    );
  }
}
