import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/commom_widgets/product_item/properties/properties.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/utils/extensions/extensions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ValidityProductPicker extends HookConsumerWidget {
  const ValidityProductPicker({super.key, required this.enterpriseCode});

  final int enterpriseCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchKey = SearchProductKey(
      enterpriseCode,
      BsRoutine.generic,
      Modules.validity,
    );
    final provider = searchProductsStateControllerProvider(searchKey);
    final results = ref.watch(provider);
    final searchText = useTextEditingController();
    final hasSearched = useState(false);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sizes.p8),
      child: Column(
        children: [
          BaseSearchProducts(
            searchProductKey: searchKey,
            searchValueController: searchText,
            autofocus: true,
            searchProducts: (exactProductCode) {
              hasSearched.value = true;
              ref
                  .read(provider.notifier)
                  .loadProducts(
                    GetProductsJsonParams(
                      searchValue: searchText.text.trim(),
                      enterpriseCodes: [enterpriseCode],
                    ),
                    exactProductCode: exactProductCode,
                  );
            },
          ),
          if (hasSearched.value || (results.value?.isNotEmpty ?? false))
            Expanded(
              child: AsyncValueWidget(
                value: results,
                tryAgain: null,
                data: (products) {
                  if (products.isEmpty) {
                    return Center(
                      child: BaseText(context.l10n.noProductsFound),
                    );
                  }
                  final packings = products
                      .where((product) => product.ProductPackingCode != null)
                      .toList(growable: false);

                  return ListView.separated(
                    padding: .zero,
                    separatorBuilder: (_, _) => const Divider(height: 0),
                    itemCount: packings.length,
                    itemBuilder: (context, index) {
                      final product = packings[index];

                      final packing = NameAndPacking(product: product).subtitle;
                      return BaseListTile(
                        contentPadding: .zero,
                        title: BaseRichText(
                          texts: [
                            if (product.PLU?.isNotEmpty ?? false)
                              BaseText.title(
                                '[${product.PLU!}] ',
                                color: context.theme.primaryColor,
                              ),
                            BaseText.titleMedium(product.Name ?? ''),
                            if (packing.isNotEmpty)
                              BaseText.titleMedium(
                                packing,
                                color: context.theme.colorScheme.secondary,
                              ),
                          ],
                        ),
                        trailing: const PlatformIcon(
                          materialIcon: Icons.chevron_right,
                          cupertinoIcon: CupertinoIcons.right_chevron,
                        ),
                        onTap: () => context.pop(product),
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
