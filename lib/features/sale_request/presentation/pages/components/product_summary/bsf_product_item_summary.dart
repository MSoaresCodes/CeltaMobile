import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart';
import 'package:celta_inventario/features/sale_request/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/sale_request/presentation/pages/components/components.dart';
import 'package:celta_inventario/features/sale_request/providers.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class BSFProductItemSummary extends ConsumerWidget {
  final ProductSummaryEntity? summary;
  final BSFProductItemEntity item;
  final bool useCard;
  final String heroPrefix;
  final bool showStock;
  final bool showInfoButton;

  const BSFProductItemSummary({
    super.key,
    this.summary,
    required this.item,
    this.useCard = true,
    required this.heroPrefix,
    required this.showStock,
    required this.showInfoButton,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.sizeOf(context);
    final controller = ref.read(insertUpdateStateControllerProvider.notifier);
    final usesTablePricing = controller.usesTablePreview(item);
    final tableName = controller.priceTableName(item);
    final priceSummary = CartSummaryTable(item: item, tableName: tableName);
    final breakLine =
        item.totalDiscountValue > 0 ||
        item.totalIncrement > 0 ||
        item.totalDeliveryTax > 0;

    final summaryContent = SingleChildScrollView(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (size.width > 200)
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FittedBox(child: DeleteSummaryButton(item: item)),
                  Expanded(
                    child: Visibility(visible: !breakLine, child: priceSummary),
                  ),
                  QuantityControlButton(item: item, isAdding: false),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        (item.quantity ?? 0).toString().toBrl(3, true),
                        style: context.theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        context.l10n.quantityShort,
                        style: context.theme.textTheme.labelSmall?.copyWith(
                          color: context.theme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  QuantityControlButton(item: item, isAdding: true),
                ],
              ),
            if (breakLine) priceSummary,
          ],
        ),
      ),
    );

    if (!useCard) {
      return summaryContent;
    }

    final args = ref.watch(saleRequestArgsProvider);
    final heroTag = '$heroPrefix-product-${item.productPackingCode}';
    final hidePrice =
        usesTablePricing ||
        item.pricePending ||
        item.isTablePriceCalculatedLocally;
    const editIcon = PlatformIcon(
      cupertinoIcon: CupertinoIcons.arrow_up_right,
      materialIcon: Icons.arrow_outward_rounded,
    );
    void openEditor() {
      context.pushNamed(
        Routes.saleRequestInsertProduct.name,
        extra: {
          'product': item,
          'summary': summary,
          'heroTag': heroTag,
          'container': ProviderScope.containerOf(context),
        },
        pathParameters: args.toPathParametersJson(),
      );
    }

    final product = summary;
    final card = product == null
        ? ProductItemWidget(
            product: item.toProductEntity(args.enterpriseCode),
            routine: BsRoutine.saleRequest,
            hideCost: true,
            hidePrice: hidePrice,
            showInfoButton: showInfoButton,
            hideCurrentAndSaleStocks: !showStock,
            showEditIcon: PlatformUtil.isCupertino,
            editIcon: editIcon,
            hideWholeInformations:
                item.wholePrice == 0 ||
                (item.priceCost?.mininumQuantityForWholeSale ?? 0) == 0,
            onTap: openEditor,
            clickableBottom: summaryContent,
          )
        : ProductSummaryCard(
            product: product,
            searchKey: args.productSearchKey,
            showInfoButton: showInfoButton,
            options: ProductSearchDisplayOptionsEntity(
              hideCost: true,
              hidePrice: hidePrice,
              hideStock: !showStock,
              hideWholesale:
                  (product.wholePracticedPrice ?? 0) == 0 ||
                  (product.minimumWholeQuantity ?? 0) == 0,
            ),
            trailing: PlatformUtil.isCupertino
                ? SelectedIconIndicator(
                    selected: false,
                    onTap: openEditor,
                    editIcon: editIcon,
                  )
                : null,
            onTap: openEditor,
            bottom: summaryContent,
          );
    return Hero(
      tag: heroTag,
      child: Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(child: card),
      ),
    );
  }
}
