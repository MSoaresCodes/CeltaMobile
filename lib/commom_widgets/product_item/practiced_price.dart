import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/localization/localization.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PracticedPrice extends ConsumerWidget {
  final ProductEntity product;
  final BSFProductPriceTypeEntity? priceTable;
  final BSFInternalPriceType? saleType;

  const PracticedPrice.legacy({
    super.key,
    required this.product,
    required BSFInternalPriceType this.saleType,
  }) : priceTable = null;

  const PracticedPrice.table({
    super.key,
    required this.product,
    required BSFProductPriceTypeEntity table,
  }) : priceTable = table,
       saleType = null;

  double get salePrice {
    final table = priceTable;
    if (table != null) return table.salePrice;
    switch (saleType) {
      case BSFInternalPriceType.retail:
        return (product.RetailPracticedPrice ?? 0);
      case BSFInternalPriceType.wholesale:
        return (product.WholePracticedPrice ?? 0);
      case BSFInternalPriceType.ecommerce:
        return (product.ECommercePracticedPrice ?? 0);
      case null:
        return 0;
    }
  }

  double? get minimumPrice {
    return priceTable?.minimumPrice ??
        switch (saleType ?? priceTable?.internalType) {
          BSFInternalPriceType.retail => product.PriceCost?.RetailMinimumPrice,
          BSFInternalPriceType.wholesale =>
            product.PriceCost?.WholeMinimumPrice,
          BSFInternalPriceType.ecommerce =>
            product.PriceCost?.ECommerceMinimumPrice,
          null => null,
        };
  }

  double? get suggestionPrice {
    return priceTable?.suggestionPrice ??
        switch (saleType ?? priceTable?.internalType) {
          BSFInternalPriceType.retail =>
            product.PriceCost?.RetailSuggestionPrice,
          BSFInternalPriceType.wholesale =>
            product.PriceCost?.WholeSuggestionPrice,
          BSFInternalPriceType.ecommerce =>
            product.PriceCost?.ECommerceSuggestionPrice,
          null => null,
        };
  }

  double get offerPrice {
    final table = priceTable;
    if (table != null) return table.offerPrice;
    switch (saleType) {
      case BSFInternalPriceType.retail:
        return (product.RetailOfferPrice ?? 0);
      case BSFInternalPriceType.wholesale:
        return (product.WholeOfferPrice ?? 0);
      case BSFInternalPriceType.ecommerce:
        return (product.ECommerceOfferPrice ?? 0);
      case null:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final table = priceTable;
    final minimum = minimumPrice;
    final suggestion = suggestionPrice;
    final tableName = table?.name ?? context.l10n.saleTypeName(saleType!);
    final priceTypeCode = table?.priceTypeCode ?? saleType!.code;
    final hasEditableOffer =
        offerPrice > 0 &&
        (table == null || (table.allowsOffer && table.isAllowedToUser));
    final packingCode = product.ProductPackingCode;
    final provider =
        hasEditableOffer && priceTypeCode > 0 && packingCode != null
        ? finishOfferControllerProvider(
            packingCode,
            product.EnterpriseCode,
            priceTypeCode,
          )
        : null;
    final offerEnded =
        provider != null && ref.watch(provider.select((s) => s.value == true));
    final displayedSalePrice = offerEnded
        ? switch (saleType) {
            BSFInternalPriceType.retail => product.RetailSalePrice ?? salePrice,
            BSFInternalPriceType.wholesale =>
              product.WholeSalePrice ?? salePrice,
            BSFInternalPriceType.ecommerce =>
              product.ECommerceSalePrice ?? salePrice,
            null => salePrice,
          }
        : salePrice;

    return Card(
      margin: const EdgeInsets.only(bottom: Sizes.p8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Sizes.p8, Sizes.p8, 0, Sizes.p8),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: .center,
          runAlignment: .center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleAndSubTitle(
                  title: tableName,
                  subTitle: displayedSalePrice,
                  subTitleIsPrice: true,
                  titleStyle: const TextStyle(
                    fontWeight: .bold,
                    color: Colors.black,
                  ),
                ),
                if (table != null && offerPrice > 0 && !offerEnded)
                  TitleAndSubTitle(
                    title: context.l10n.offerPrice,
                    subTitle: offerPrice,
                    subTitleIsPrice: true,
                  ),
                if (table == null && offerPrice > 0 && !offerEnded)
                  TitleAndSubTitle(
                    title: null,
                    subTitle: context.l10n.onOffer,
                    subTitleStyle: context.theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.red,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                if (saleType == BSFInternalPriceType.wholesale &&
                    (product.MinimumWholeQuantity ?? 0) > 0)
                  TitleAndSubTitle(
                    title: context.l10n.minimumWholesaleQuantity,
                    subTitle: product.MinimumWholeQuantity.toString().toBrl(
                      2,
                      true,
                    ),
                    subTitleStyle: context.theme.textTheme.bodyMedium?.copyWith(
                      color: context.theme.colorScheme.secondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                if ((minimum ?? 0) > 0)
                  TitleAndSubTitle(
                    title: context.l10n.minimumPrice,
                    subTitle: minimum,
                    subTitleIsPrice: true,
                  ),
                if ((suggestion ?? 0) > 0)
                  TitleAndSubTitle(
                    title: context.l10n.suggestedPrice,
                    subTitle: suggestion,
                    subTitleIsPrice: true,
                  ),
              ],
            ),
            if (provider != null && !offerEnded)
              _FinishOffer(
                product: product,
                provider: provider,
                tableName: tableName,
              ),
          ],
        ),
      ),
    );
  }
}

class _FinishOffer extends ConsumerWidget {
  const _FinishOffer({
    required this.product,
    required this.provider,
    required this.tableName,
  });

  final ProductEntity product;
  final FinishOfferControllerProvider provider;
  final String tableName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaSize = MediaQuery.sizeOf(context);

    return AsyncValueWidget(
      value: ref.watch(
        canAccessResourceStateControllerProvider(
          BsRoutine.adjustSalePrice,
          BsResource.adjustSalePrice,
        ),
      ),
      tryAgain: () => ref.invalidate(
        canAccessResourceStateControllerProvider(
          BsRoutine.adjustSalePrice,
          BsResource.adjustSalePrice,
        ),
      ),
      data: (canAccess) {
        if (!canAccess) {
          return const SizedBox.shrink();
        }
        return Consumer(
          builder: (context, ref, _) {
            ref.listen(provider, (_, next) {
              next.showAlertDialogOnError(context);
            });
            return PrimaryTextButton(
              text: context.l10n.endOfferAction,
              color: Colors.red,
              isLoading: ref.watch(provider.select((s) => s.isLoading)),
              platformIcon: mediaSize.width < 300
                  ? null
                  : const PlatformIcon(
                      cupertinoIcon: CupertinoIcons.clear,
                      materialIcon: Icons.close,
                      color: Colors.red,
                    ),
              onPressed: () async {
                final confirmed = await showAlertDialog(
                  context: context,
                  title: context.l10n.endNamedOffer(tableName),
                  cancelActionText: context.l10n.cancel,
                  defaultActionText: context.l10n.yes,
                  content: context.l10n.confirmEndNamedOffer(tableName),
                );

                if (confirmed != true || !context.mounted) return;
                await ref
                    .read(provider.notifier)
                    .finish(product: product, now: DateTime.now());
              },
            );
          },
        );
      },
    );
  }
}
