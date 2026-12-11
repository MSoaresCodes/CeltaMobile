import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InfoButton extends ConsumerWidget {
  final ProductItemWidget widget;
  const InfoButton(this.widget, {super.key});

  bool get showPrices => [
    BsRoutine.generic,
    BsRoutine.saleRequest,
    BsRoutine.buyRequest,
    BsRoutine.transferRequest,
    BsRoutine.priceConference,
    BsRoutine.adjustStock,
    BsRoutine.adjustSalePrice,
    BsRoutine.buyQuotation,
  ].any((x) => x == widget.routine);

  bool get showStocks =>
      widget.product.Stocks?.any((x) => x.StockQuantity >= 0) ?? false;

  bool get showMargins => [
    widget.product.PriceCost?.RetailMargin,
    widget.product.PriceCost?.RetailMinimumMargin,
    widget.product.PriceCost?.RetailOfferMargin,
    widget.product.PriceCost?.WholeMargin,
    widget.product.PriceCost?.WholeMinimumMargin,
    widget.product.PriceCost?.WholeOfferMargin,
    widget.product.PriceCost?.ECommerceMargin,
    widget.product.PriceCost?.ECommerceMinimumMargin,
    widget.product.PriceCost?.ECommerceOfferMargin,
  ].any((x) => x != null && x > 0);

  bool get showCosts => [
    widget.product.LiquidCost,
    widget.product.LiquidCostMidle,
    widget.product.FiscalCost,
    widget.product.FiscalLiquidCost,
    widget.product.OperationalCost,
    widget.product.RealCost,
    widget.product.RealLiquidCost,
    widget.product.ReplacementCost,
    widget.product.ReplacementCostMidle,
  ].where((e) => e != null && e != -1).isNotEmpty;

  bool get showShoppings =>
      widget.product.LastBuyEntrances?.isNotEmpty ?? false;

  bool get showAddresses =>
      widget.product.StorageAreaAddress != null ||
      (widget.product.StockByEnterpriseAssociateds?.length ?? 0) > 0;

  int get showQuantity => [
    showPrices,
    showStocks,
    showAddresses,
    showShoppings,
    showCosts,
    showMargins,
  ].where((e) => e == true).length;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (widget.showInfoButton == false) {
      return const SizedBox.shrink();
    } else if (widget.routine == BsRoutine.researchOfPrice) {
      return const SizedBox.shrink();
    } else if (showQuantity < 2) {
      //should be bigger than 2 to avoid error in the bottomNavigationBar
      return const SizedBox.shrink();
    } else if (widget.routine == BsRoutine.goodsReceiving) {
      return const SizedBox.shrink();
    }

    final product = widget.product;
    final packingCode = product.ProductPackingCode;
    if (showPrices && packingCode != null) {
      final tables = product.priceTypes;
      final offerCodes = tables == null
          ? [
              if ((product.RetailOfferPrice ?? 0) > 0) SaleType.retail.code,
              if ((product.WholeOfferPrice ?? 0) > 0) SaleType.whole.code,
              if ((product.ECommerceOfferPrice ?? 0) > 0)
                SaleType.ecommerce.code,
            ]
          : [
              for (final table in tables)
                if (table.priceTypeCode > 0 &&
                    table.offerPrice > 0 &&
                    table.allowsOffer &&
                    table.isAllowedToUser)
                  table.priceTypeCode,
            ];
      for (final code in offerCodes) {
        // Keep the offer result for as long as the product's info button exists.
        //TODO test this
        ref.listen(
          finishOfferControllerProvider(
            packingCode,
            product.EnterpriseCode,
            code,
          ),
          (_, _) {},
        );
      }
    }

    return FittedBox(
      child: PrimaryTextButton(
        text: context.l10n.info,
        platformIcon: PlatformIcon(
          cupertinoIcon: CupertinoIcons.info_circle_fill,
          materialIcon: Icons.info,
          color: context.theme.primaryColor,
          size: 18,
        ),
        onPressed: () {
          FocusManager.instance.primaryFocus?.unfocus();
          showModalPage(
            ProductInfoModal(
              product: widget.product,
              routine: widget.routine,
              showPrices: showPrices,
              showStocks: showStocks,
              showAddresses: showAddresses,
              showShoppings: showShoppings,
              showCosts: showCosts,
              showMargins: showMargins,
            ),
            context,
          );
        },
      ),
    );
  }
}
