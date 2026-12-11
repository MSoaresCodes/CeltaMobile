import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/localization/localization.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PracticedPrice extends StatelessWidget {
  final ProductEntity product;
  final BSFProductPriceTypeEntity? priceTable;
  final SaleType? saleType;

  const PracticedPrice.legacy({
    super.key,
    required this.product,
    required SaleType this.saleType,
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
      case SaleType.retail:
        return (product.RetailPracticedPrice ?? 0);
      case SaleType.whole:
        return (product.WholePracticedPrice ?? 0);
      case SaleType.ecommerce:
        return (product.ECommercePracticedPrice ?? 0);
      case null:
        return 0;
    }
  }

  double get offerPrice {
    final table = priceTable;
    if (table != null) return table.offerPrice;
    switch (saleType) {
      case SaleType.retail:
        return (product.RetailOfferPrice ?? 0);
      case SaleType.whole:
        return (product.WholeOfferPrice ?? 0);
      case SaleType.ecommerce:
        return (product.ECommerceOfferPrice ?? 0);
      case null:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final table = priceTable;
    final tableName = table?.name ?? context.l10n.saleTypeName(saleType!);
    final priceTypeCode = table?.priceTypeCode ?? saleType!.code;
    final hasEditableOffer =
        offerPrice > 0 &&
        (table == null || (table.allowsOffer && table.isAllowedToUser));
    return Card(
      margin: const EdgeInsets.only(bottom: Sizes.p8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Sizes.p8, Sizes.p8, 0, Sizes.p8),
        child: Row(
          children: [
            Expanded(
              flex: 60,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleAndSubTitle(
                    title: tableName,
                    subTitle: salePrice,
                    subTitleIsPrice: true,
                  ),
                  if (table != null && offerPrice > 0)
                    TitleAndSubTitle(
                      title: context.l10n.offerPrice,
                      subTitle: offerPrice,
                      subTitleIsPrice: true,
                    ),
                  if (table == null && offerPrice > 0)
                    TitleAndSubTitle(
                      title: null,
                      subTitle: context.l10n.onOffer,
                      subTitleStyle: context.theme.textTheme.bodyMedium
                          ?.copyWith(
                            color: Colors.red,
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  if (saleType == SaleType.whole &&
                      (product.MinimumWholeQuantity ?? 0) > 0)
                    TitleAndSubTitle(
                      title: context.l10n.minimumWholesaleQuantity,
                      subTitle: product.MinimumWholeQuantity.toString().toBrl(
                        2,
                        true,
                      ),
                      subTitleStyle: context.theme.textTheme.bodyMedium
                          ?.copyWith(
                            color: context.theme.colorScheme.secondary,
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                ],
              ),
            ),
            if (priceTypeCode > 0 && hasEditableOffer)
              _FinishOffer(
                product: product,
                priceTypeCode: priceTypeCode,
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
    required this.priceTypeCode,
    required this.tableName,
  });

  final ProductEntity product;
  final int priceTypeCode;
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
        return Expanded(
          flex: 40,
          child: Consumer(
            builder: (_, ref, _) {
              return PrimaryTextButton(
                text: context.l10n.endOfferAction,
                color: Colors.red,
                isLoading: ref.watch(
                  finishOfferControllerProvider(
                    product.ProductPackingCode!,
                    product.EnterpriseCode,
                  ).select((s) => s.isLoading),
                ),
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
                  ref
                      .read(
                        finishOfferControllerProvider(
                          product.ProductPackingCode!,
                          product.EnterpriseCode,
                        ).notifier,
                      )
                      .finish(
                        product: product,
                        priceTypeCode: priceTypeCode,
                        now: DateTime.now(),
                      );
                },
              );
            },
          ),
        );
      },
    );
  }
}
