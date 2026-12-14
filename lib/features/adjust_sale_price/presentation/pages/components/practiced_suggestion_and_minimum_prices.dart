import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/localization/localization.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

extension _ProductPriceExt on ProductEntity {
  double? getSuggestion(BSFInternalPriceType? saleType) {
    if (PriceCost == null) return null;
    return switch (saleType) {
      BSFInternalPriceType.retail => PriceCost!.RetailSuggestionPrice,
      BSFInternalPriceType.wholesale => PriceCost!.WholeSuggestionPrice,
      BSFInternalPriceType.ecommerce => PriceCost!.ECommerceSuggestionPrice,
      _ => null,
    };
  }

  double? getMinimumPrice(BSFInternalPriceType? saleType) {
    if (PriceCost == null) return null;
    return switch (saleType) {
      BSFInternalPriceType.retail => PriceCost!.RetailMinimumPrice,
      BSFInternalPriceType.wholesale => PriceCost!.WholeMinimumPrice,
      BSFInternalPriceType.ecommerce => PriceCost!.ECommerceMinimumPrice,
      _ => null,
    };
  }
}

class PracticedSuggestionAndMinimumPrices extends ConsumerWidget {
  final ProductEntity product;
  final int enterpriseCode;
  const PracticedSuggestionAndMinimumPrices({
    super.key,
    required this.product,
    required this.enterpriseCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (selectedTable, internalPriceType, selectedPriceType) = ref.watch(
      uIStateControllerProvider(enterpriseCode, product.PLU!).select(
        (s) => (
          s.value?.selectedTable,
          s.value?.internalPriceType,
          s.value?.selectedPriceType,
        ),
      ),
    );
    if (selectedTable == null) return const SizedBox.shrink();

    final row = product.priceTypes?.firstWhereOrNull(
      (e) => e.priceTypeCode == selectedTable.code,
    );
    final isOffer = selectedPriceType == PriceType.offer;
    final practicedPrice = isOffer && row?.offerPrice == 0
        ? null
        : isOffer
        ? row?.offerPrice
        : row?.salePrice;
    final suggestionPrice =
        row?.suggestionPrice ?? product.getSuggestion(internalPriceType);
    final minimumPrice =
        row?.minimumPrice ?? product.getMinimumPrice(internalPriceType);
    final emptyMessage = switch (row) {
      null when product.priceTypes == null =>
        context.l10n.adjustmentCurrentPriceUnavailable,
      null => context.l10n.adjustmentNoTablePrice,
      _ => context.l10n.adjustmentNoActiveOffer,
    };

    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RepaintBoundary(
            child: _SuggestionItem(
              title: "${context.l10n.currentPrice} ",
              value: practicedPrice,
              emptyMessage: emptyMessage,
              anotherMessage:
                  minimumPrice != null &&
                      minimumPrice > 0 &&
                      practicedPrice != null &&
                      practicedPrice < minimumPrice
                  ? TextSpan(
                      text: context.l10n.belowMinimum,
                      style: context.theme.textTheme.titleSmall!.copyWith(
                        color: Colors.red,
                      ),
                    )
                  : null,
            ),
          ),
          if (internalPriceType != null || (suggestionPrice ?? 0) > 0)
            _SuggestionItem(
              title: "${context.l10n.suggestedPrice} ",
              value: suggestionPrice == 0 ? null : suggestionPrice,
              emptyMessage: context.l10n.missingSuggestedPrice(
                selectedPriceType,
                internalPriceType,
              ),
            ),
          if (minimumPrice != null && minimumPrice > 0)
            _SuggestionItem(
              title: "${context.l10n.minimumPrice} ",
              value: minimumPrice,
              emptyMessage: "",
            ),
        ],
      ),
    );
  }
}

class _SuggestionItem extends StatelessWidget {
  final String title;
  final double? value;
  final String emptyMessage;
  final TextSpan? anotherMessage;
  const _SuggestionItem({
    required this.title,
    required this.value,
    required this.emptyMessage,
    this.anotherMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (value == null) {
      return BaseText.title(
        emptyMessage,
        color: Colors.red,
        textAlign: TextAlign.start,
      );
    }
    return RichText(
      text: TextSpan(
        text: title,
        style: context.theme.textTheme.titleSmall,
        children: [
          TextSpan(
            text: "R\$ ",
            style: context.theme.textTheme.bodySmall?.copyWith(fontSize: 10),
          ),
          TextSpan(
            text: value.toString().toBrl(),
            style: context.theme.textTheme.bodyMedium,
          ),
          ?anotherMessage,
        ],
      ),
    );
  }
}
