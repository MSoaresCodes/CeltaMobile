import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class DailySalesPage extends HookWidget {
  final int enterpriseCode;

  const DailySalesPage({super.key, required this.enterpriseCode});

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final day = useState(today);
    final cancelled = useState(false);
    final query = SaleMovementQuery.daily(
      enterpriseId: enterpriseCode,
      billingDay: day.value,
      cancelled: cancelled.value,
    );

    return BaseScaffold(
      isScrollable: false,
      padding: const EdgeInsets.all(Sizes.p8),
      appBar: BaseAppBar(
        title: context.l10n.coreModulesSearchSales,
        selectedEnterpriseCode: enterpriseCode,
      ),
      body: Column(
        children: [
          Wrap(
            spacing: Sizes.p8,
            runSpacing: Sizes.p4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                //TODO create a new BaseOutlinedButton and use it here
                icon: const PlatformIcon(
                  materialIcon: Icons.calendar_today,
                  cupertinoIcon: CupertinoIcons.calendar,
                ),
                label: BaseText(
                  MaterialLocalizations.of(
                    context,
                  ).formatCompactDate(day.value),
                ),
                onPressed: () async {
                  final selected = await GetNewDate.get(
                    context: context,
                    currentSelectedDate: day.value,
                    minimumDate: DateTime(1900),
                    maximumDate: today,
                    insertHoursAndMinutes: false,
                  );
                  if (!context.mounted || selected == null) return;
                  final selectedDay = DateUtils.dateOnly(selected);
                  if (selectedDay == day.value) return;
                  day.value = selectedDay;
                },
              ),
              BaseSegmentedButtons<bool>(
                items: const [false, true],
                selectedValue: cancelled.value,
                itemLabelBuilder: (value) => value
                    ? context.l10n.salesCancelledFilter
                    : context.l10n.salesNotCancelledFilter,
                onChanged: (value) => cancelled.value = value,
              ),
            ],
          ),
          gapH8,
          Expanded(child: DailySalesResults(query: query)),
        ],
      ),
    );
  }
}
