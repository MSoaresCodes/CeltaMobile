import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/exceptions/exceptions.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/daily/components/components.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DailySalesScrollableResults extends ConsumerWidget {
  final SaleMovementQuery query;

  const DailySalesScrollableResults({super.key, required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = dailySalesResultsControllerProvider(query);
    final result = ref.watch(provider).asData?.value;
    if (result == null) return const SizedBox.shrink();

    return Column(
      children: [
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              final metrics = notification.metrics;
              if (notification is ScrollUpdateNotification &&
                  notification.scrollDelta != null &&
                  notification.scrollDelta! > 0 &&
                  metrics.axis == Axis.vertical &&
                  metrics.extentAfter <= Sizes.p120 &&
                  !result.isLoadingMore &&
                  result.actualPage < result.totalPages &&
                  !result.loadMoreFailed) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!context.mounted ||
                      !identical(ref.read(provider).asData?.value, result)) {
                    return;
                  }
                  ref.read(provider.notifier).loadMore();
                });
                WidgetsBinding.instance.ensureVisualUpdate();
              }
              return false;
            },
            child: DailySalesTable(
              items: result.items,
              actualPage: result.actualPage,
              totalPages: result.totalPages,
              refreshProvider: dailySalesProvider(query),
              onSaleSelected: (sale) {
                final movementId = sale.id;
                final document = sale.documentNumber;
                final billing = sale.dateHourOfBilling;
                if (sale.enterpriseId != query.enterpriseId ||
                    movementId == null ||
                    movementId <= 0 ||
                    document == null ||
                    document.isEmpty ||
                    billing == null) {
                  showExceptionAlertDialog(
                    context: context,
                    title: context.l10n.coreModulesSearchSales,
                    exception: context.l10n.noSalesFound,
                  );
                  return;
                }
                context.pushNamed(
                  Routes.searchSalesDetails.name,
                  pathParameters: {
                    'enterpriseCode': query.enterpriseId.toString(),
                    'movementId': movementId.toString(),
                  },
                  queryParameters: {
                    'day': DateUtils.dateOnly(billing).toIso8601String(),
                    'document': document,
                  },
                );
              },
            ),
          ),
        ),
        if (result.isLoadingMore) const LinearProgressIndicator(),
        if (result.loadMoreError case final error?) ...[
          BaseText.error(parseErrorMessage(error, translations: context.l10n)),
          PrimaryTextButton(
            onPressed: () => ref.read(provider.notifier).loadMore(retry: true),
            text: context.l10n.retryLoadingMoreSales,
          ),
        ],
      ],
    );
  }
}
