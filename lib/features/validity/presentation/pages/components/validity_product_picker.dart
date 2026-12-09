import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/validity/presentation/pages/components/components.dart';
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
  });

  final int enterpriseCode;
  final ProductEntity? selected;
  final ValueChanged<ProductEntity>? onSelected;
  final Widget? editor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchKey = SearchProductKey(
      enterpriseCode,
      BsRoutine.generic,
      Modules.validity,
      anotherKey: onSelected == null ? null : 'validity-batch-entry',
    );
    final searchProductsProvider = searchProductsStateControllerProvider(
      searchKey,
    );
    final results = ref.watch(searchProductsProvider);
    final searchText = useTextEditingController();
    final hasSearched = useState(false);

    return Column(
      children: [
        BaseSearchProducts(
          searchProductKey: searchKey,
          searchValueController: searchText,
          autofocus: onSelected == null,
          searchProducts: (exactProductCode) {
            hasSearched.value = true;
            ref
                .read(searchProductsProvider.notifier)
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
                      (e) => onSelected == null
                          ? e.ProductPackingCode != null
                          : (e.ProductCode ?? 0) > 0 &&
                                (e.ProductPackingCode ?? 0) > 0,
                    )
                    .toList();
                bool isSelected(ProductEntity product) =>
                    product.ProductCode == selected?.ProductCode &&
                    product.ProductPackingCode == selected?.ProductPackingCode;
                if (packings.isEmpty) {
                  return Center(child: BaseText(context.l10n.noProductsFound));
                }
                return ListView.separated(
                  padding: const .only(top: Sizes.p8),
                  separatorBuilder: (_, _) =>
                      onSelected == null ? const Divider(height: 0) : gapH8,
                  itemCount: packings.length,
                  itemBuilder: (context, index) {
                    final product = packings[index];

                    final addedQuantities = ref.watch(
                      validityAddProductsDraftsControllerProvider(
                        enterpriseCode,
                      ).select(
                        (s) => s.rows
                            .where((e) => e.product.PLU == product.PLU)
                            .fold<double>(
                              0,
                              (p, e) => p + (e.draft.quantity ?? 0),
                            ),
                      ),
                    );

                    final title = ValidityProductTitle(
                      plu: product.PLU ?? '',
                      name: product.Name ?? '',
                      packing:
                          (product.PackingAbbreviation ??
                                  product.PackingQuantity?.toBrl(3, true) ??
                                  product.formattedPacking)
                              .formattedPacking() ??
                          '',
                    );

                    final subtitle = addedQuantities > 0
                        ? TitleAndSubTitle(
                            title: context.l10n.quantity,
                            subTitle: addedQuantities.toString().toBrl(3, true),
                            subTitleStyle: TextStyle(
                              color: context.theme.primaryColor,
                              fontWeight: .bold,
                            ),
                          )
                        : null;

                    final select = onSelected;
                    if (select == null) {
                      return BaseListTile(
                        contentPadding: .zero,
                        title: title,
                        subtitle: subtitle,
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
                      subtitle: subtitle,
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
    );
  }
}
