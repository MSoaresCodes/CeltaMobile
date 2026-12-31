import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/extensions/extensions.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ProductDetailSections extends StatelessWidget {
  final ProductDetailsEntity details;
  final ProductDetailAvailabilityEntity available;
  final bool hideWholesale;
  const ProductDetailSections({
    super.key,
    required this.details,
    required this.available,
    required this.hideWholesale,
  });

  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    final sections = <String, Widget>{
      if (available.prices &&
          details.hasPrices(
            showMargins: available.margins,
            hideWholesale: hideWholesale,
          ))
        text.prices: ProductDetailPrices(
          prices: details.prices,
          priceTypes: details.priceTypes,
          showMargins: available.margins,
          hideWholesale: hideWholesale,
        ),
      if (available.stocks && details.stocks?.isNotEmpty == true)
        text.stocks: ProductDetailStocks(stocks: details.stocks!),
      if (available.addresses && details.hasAddresses)
        text.addresses: ProductDetailAddresses(
          address: details.storageAreaAddress,
          associated: details.stockByEnterpriseAssociateds ?? const [],
          showStocks: available.stocks,
        ),
      if (available.purchaseHistory &&
          details.lastBuyEntrances?.isNotEmpty == true)
        text.purchases: ProductDetailPurchases(
          enterprise: details.identity.enterpriseCode,
          purchases: details.lastBuyEntrances!,
        ),
      if (available.costs && details.hasCosts)
        text.costs: ProductDetailCosts(costs: details.costs!),
      if (available.margins && details.hasMargins(hideWholesale: hideWholesale))
        text.margins: ProductDetailMargins(
          margins: details.margins!,
          hideWholesale: hideWholesale,
        ),
    };
    if (sections.isEmpty) return Center(child: BaseText(text.noResultsFound));
    final pages = [
      for (final section in sections.entries)
        ListView(
          key: PageStorageKey(section.key),
          padding: const EdgeInsets.all(Sizes.p16),
          children: [
            BaseText.headline(section.key, textAlign: TextAlign.center),
            gapH16,
            section.value,
          ],
        ),
    ];
    if (pages.length == 1) return pages.single;
    return DefaultTabController(
      length: pages.length,
      child: Scaffold(
        body: TabBarView(children: pages),
        bottomNavigationBar: TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [for (final label in sections.keys) Tab(text: label)],
        ),
      ),
    );
  }
}
