import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PriceTableSelector extends ConsumerWidget {
  final String plu;
  final int enterpriseCode;
  const PriceTableSelector({
    super.key,
    required this.plu,
    required this.enterpriseCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiStateProvider = uIStateControllerProvider(enterpriseCode, plu);
    final (tables, selectedTable) = ref.watch(
      uiStateProvider.select(
        (s) => (s.value?.editableTables, s.value?.selectedTable),
      ),
    );
    if (tables == null) return const SizedBox.shrink();
    if (selectedTable == null) {
      return BaseText(context.l10n.adjustmentNoEditableTables);
    }

    return Column(
      children: [
        TitleWidget(title: context.l10n.adjustmentPriceTable),
        gapH8,
        BaseDropDown<int>(
          label: context.l10n.adjustmentPriceTable,
          selectedItem: selectedTable.code,
          items: [
            for (final table in tables)
              DropdownMenuItem(
                value: table.code,
                child: BaseText(
                  table.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (code) => ref
              .read(uiStateProvider.notifier)
              .updateValues(selectedTableCode: code),
        ),
      ],
    );
  }
}
