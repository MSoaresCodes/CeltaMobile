import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/validity/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/extensions/extensions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ValiditySearchPage extends ConsumerWidget {
  const ValiditySearchPage({super.key, required this.enterpriseCode});
  final int enterpriseCode;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BaseScaffold(
      isScrollable: false,
      appBar: BaseAppBar(
        title: context.l10n.coreModulesValidity,
        selectedEnterpriseCode: enterpriseCode,
      ),
      body: Column(
        children: [
          ValiditySearchFilters(
            key: ValueKey(enterpriseCode),
            enterpriseCode: enterpriseCode,
          ),
          gapH8,
          ValidityProducts(enterpriseCode: enterpriseCode),
        ],
      ),
    );
  }
}
