import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/details/components/components.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SaleMovementDetailsPage extends ConsumerWidget {
  final SaleMovementQuery? query;

  const SaleMovementDetailsPage({super.key, required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = this.query;
    final provider = query == null ? null : saleMovementDetailsProvider(query);
    final l10n = context.l10n;

    Future<void> open({required bool capture}) async {
      if (query == null) return;
      Future<void> push(PaymentReceiptInput? receipt) async {
        await context.pushNamed<void>(
          Routes.searchSalesPaymentChange.name,
          pathParameters: {
            'enterpriseCode': query.enterpriseId.toString(),
            'movementId': query.movementId.toString(),
          },
          queryParameters: {
            'day': query.billingDay.toIso8601String(),
            'document': query.documentNumber!,
          },
          extra: receipt == null ? null : {'receipt': receipt},
        );
      }

      if (!capture) return push(null);
      final releaseImage = ref
          .read(receiptCaptureControllerProvider.notifier)
          .releaseImage;
      // A sheet returns its result before its exit transition finishes.
      ModalRoute<dynamic>? sheet;
      final receipt = await showModalPage<PaymentReceiptInput>(
        Builder(
          builder: (sheetContext) {
            sheet = ModalRoute.of(sheetContext);
            return ReceiptCapture(query);
          },
        ),
        context,
      );
      if (receipt == null) return;
      try {
        await sheet?.completed;
        if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) {
          return;
        }
        await push(receipt);
      } finally {
        await releaseImage(receipt.imagePath);
      }
    }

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
                            onOpen: open,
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
