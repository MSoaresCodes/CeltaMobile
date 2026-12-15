import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/daily/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DailySalesResults extends ConsumerWidget {
  final int enterpriseCode;

  const DailySalesResults({super.key, required this.enterpriseCode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(dailySalesQueryControllerProvider(enterpriseCode));

    if (query == null) {
      return const SizedBox.shrink();
    }

    void reload() => ref.invalidate(dailySalesProvider(query));
    return AsyncValueWidget(
      value: ref.watch(dailySalesResultsControllerProvider(query)),
      tryAgain: reload,
      data: (result) => result.items.isEmpty
          ? Center(child: BaseText(context.l10n.noSalesFound))
          : DailySalesScrollableResults(key: ValueKey(query), query: query),
    );
  }
}
