import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/details/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SaleMovementDetailsPage extends ConsumerWidget {
  final SaleMovementQuery? query;

  const SaleMovementDetailsPage({super.key, required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = this.query;
    final provider = query == null ? null : saleMovementDetailsProvider(query);
    final l10n = context.l10n;

    return BaseScaffold(
      isScrollable: false,
      padding: const EdgeInsets.all(Sizes.p12),
      appBar: BaseAppBar(
        title: l10n.saleMovementDetails,
        selectedEnterpriseCode: query?.enterpriseId,
      ),
      body: provider == null
          ? Center(child: BaseText(l10n.noSalesFound))
          : Center(
              child: SizedBox(
                width: Breakpoint.tablet,
                child: AsyncValueWidget(
                  value: ref.watch(provider),
                  tryAgain: () => ref.invalidate(provider),
                  data: (sale) {
                    if (sale == null) {
                      return Center(child: BaseText(l10n.noSalesFound));
                    }

                    final paymentCount = sale.paymentFinalizations?.length ?? 0;
                    return CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: SaleMovementHeader(sale: sale),
                        ),
                        SliverToBoxAdapter(
                          child: SaleMovementPaymentHeader(
                            count: paymentCount,
                            query:
                                query != null &&
                                    sale.isCancelled != true &&
                                    query.movementId != null &&
                                    query.movementId == sale.id &&
                                    query.enterpriseId == sale.enterpriseId
                                ? query
                                : null,
                          ),
                        ),
                        if (paymentCount > 0) SaleMovementPayments(sale: sale),
                        if (sale.products?.isNotEmpty ?? false) ...[
                          gapSliverH12,
                          SliverToBoxAdapter(
                            child: BaseText.titleMedium(l10n.products),
                          ),
                          SaleMovementProducts(sale: sale),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
    );
  }
}
