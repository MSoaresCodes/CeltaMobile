import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ValidityAddProductsPage extends StatelessWidget {
  const ValidityAddProductsPage({super.key, required this.enterpriseCode});

  final int enterpriseCode;

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: BaseAppBar(
        title: context.l10n.addValidityRecords,
        selectedEnterpriseCode: enterpriseCode,
      ),
      body: const SizedBox.shrink(),
    );
  }
}
