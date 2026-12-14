import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DailySalesResults extends ConsumerWidget {
  final SaleMovementQuery query;

  const DailySalesResults({super.key, required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = dailySalesResultsControllerProvider(query);
    void reload() => ref.invalidate(dailySalesProvider(query));

    return AsyncValueWidget(
      value: ref.watch(provider),
      tryAgain: reload,
      data: (result) => Column(
        children: [
          Expanded(
            child: result.items.isEmpty
                ? Center(child: BaseText(context.l10n.noSalesFound))
                : DailySalesScrollableResults(
                    key: ValueKey(query),
                    query: query,
                  ),
          ),
          IconButton(
            tooltip: context.l10n.refreshSales,
            onPressed: reload,
            icon: const PlatformIcon(
              materialIcon: Icons.refresh,
              cupertinoIcon: CupertinoIcons.refresh,
            ),
          ),
        ],
      ),
    );
  }
}
