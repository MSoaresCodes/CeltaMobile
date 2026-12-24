import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/daily/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class DailySalesPage extends StatelessWidget {
  final int enterpriseCode;

  const DailySalesPage({super.key, required this.enterpriseCode});

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      isScrollable: false,
      usePadding: false,
      appBar: BaseAppBar(
        title: context.l10n.coreModulesSearchSales,
        selectedEnterpriseCode: enterpriseCode,
      ),
      body: Column(
        children: [
          gapH8,
          DailySalesFilters(enterpriseCode: enterpriseCode),
          gapH8,
          Expanded(child: DailySalesResults(enterpriseCode: enterpriseCode)),
        ],
      ),
    );
  }
}
