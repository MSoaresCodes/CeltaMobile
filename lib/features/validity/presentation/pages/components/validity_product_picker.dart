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
  const ValidityProductPicker({
    super.key,
    required this.enterpriseCode,
    this.selected,
    this.onSelected,
    this.editor,
    this.includeSelected = false,
  });

  final int enterpriseCode;
  final ProductEntity? selected;
  final ValueChanged<ProductEntity>? onSelected;
  final Widget? editor;
  final bool includeSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchKey = SearchProductKey(
      enterpriseCode,
      BsRoutine.generic,
      Modules.validity,
      anotherKey: onSelected == null ? null : 'validity-batch-entry',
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
            autofocus: onSelected == null,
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
          if (hasSearched.value ||
              (results.value?.isNotEmpty ?? false) ||
              selected != null)
            Expanded(
              child: AsyncValueWidget(
                value: results,
                tryAgain: null,
                data: (products) {
                  final packings = products
                      .where(
                        (product) => onSelected == null
                            ? product.ProductPackingCode != null
                            : (product.ProductCode ?? 0) > 0 &&
                                  (product.ProductPackingCode ?? 0) > 0,
                      )
                      .toList();
                  bool isSelected(ProductEntity product) =>
                      product.ProductCode == selected?.ProductCode &&
                      product.ProductPackingCode ==
                          selected?.ProductPackingCode;
                  if (selected case final product? when includeSelected) {
                    if (!packings.any(isSelected)) packings.add(product);
                  }
                  if (packings.isEmpty) {
                    return Center(
                      child: BaseText(context.l10n.noProductsFound),
                    );
                  }
                  return ListView.separated(
                    padding: const .only(top: Sizes.p8),
                    separatorBuilder: (_, _) =>
                        onSelected == null ? const Divider(height: 0) : gapH8,
                    itemCount: packings.length,
                    itemBuilder: (context, index) {
                      final product = packings[index];

                      final packing = NameAndPacking(product: product).subtitle;
                      final title = BaseRichText(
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
                      );

                      final select = onSelected;
                      if (select == null) {
                        return BaseListTile(
                          contentPadding: .zero,
                          title: title,
                          trailing: const PlatformIcon(
                            materialIcon: Icons.chevron_right,
                            cupertinoIcon: CupertinoIcons.right_chevron,
                          ),
                          onTap: () => context.pop(product),
                        );
                      }

                      final expanded = isSelected(product);
                      return ExpansionTile(
                        key: ValueKey((
                          product.ProductCode,
                          product.ProductPackingCode,
                          expanded,
                        )),
                        initiallyExpanded: expanded,
                        title: title,
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: Sizes.p8,
                        ),
                        childrenPadding: const EdgeInsets.symmetric(
                          horizontal: Sizes.p8,
                        ),
                        onExpansionChanged: (isExpanded) {
                          if (isExpanded != expanded) select(product);
                        },
                        children: [if (expanded) ?editor],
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
