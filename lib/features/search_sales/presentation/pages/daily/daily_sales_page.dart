import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/daily/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class DailySalesPage extends HookConsumerWidget {
  final int enterpriseCode;

  const DailySalesPage({super.key, required this.enterpriseCode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = DateUtils.dateOnly(DateTime.now());
    final day = useState(today);
    final cancelled = useState(false);
    final couponController = useTextEditingController();
    final expansibleController = useExpansibleController();
    final queryProvider = dailySalesQueryControllerProvider(enterpriseCode);
    final query = ref.watch(queryProvider);

    if (query != null) {
      ref.listen(dailySalesResultsControllerProvider(query), (p, n) {
        n.doOnSuccess(p, () {
          if (n.value?.items.isNotEmpty ?? false) {
            expansibleController.collapse();
          }
        });
      });
    }

    void searchSales() {
      ref
          .read(queryProvider.notifier)
          .search(
            billingDay: day.value,
            cancelled: cancelled.value,
            couponNumber: couponController.text,
          );
    }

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
          SizedBox(
            width: Breakpoint.tablet,
            child: Padding(
              padding: const .symmetric(horizontal: Sizes.p8),
              child: ExpansionTile(
                controller: expansibleController,
                initiallyExpanded: true,
                title: BaseText.title(context.l10n.searchFilters),
                childrenPadding: const .fromLTRB(
                  Sizes.p8,
                  0,
                  Sizes.p8,
                  Sizes.p8,
                ),
                children: [
                  Wrap(
                    alignment: .center,
                    runAlignment: .center,
                    crossAxisAlignment: .center,
                    spacing: Sizes.p8,
                    runSpacing: Sizes.p8,
                    children: [
                      OutlinedButton.icon(
                        //TODO create a new BaseOutlinedButton and use it here
                        icon: const PlatformIcon(
                          materialIcon: Icons.calendar_today,
                          cupertinoIcon: CupertinoIcons.calendar,
                        ),
                        label: BaseText(day.value.formatDate()),
                        onPressed: () async {
                          final selected = await GetNewDate.get(
                            context: context,
                            currentSelectedDate: day.value,
                            minimumDate: today.subtract(
                              const Duration(days: 365 * 5),
                            ),
                            maximumDate: today,
                            insertHoursAndMinutes: false,
                          );
                          if (!context.mounted || selected == null) return;
                          final selectedDay = DateUtils.dateOnly(selected);
                          if (selectedDay == day.value) return;
                          day.value = selectedDay;
                        },
                      ),
                      SizedBox(
                        width: 205,
                        child: BaseCheckBox(
                          name: context.l10n.salesCancelledFilter,
                          enabled: cancelled.value,
                          onChanged: (value) => cancelled.value = value == true,
                        ),
                      ),
                      Row(
                        children: [
                          SizedBox(
                            width: 200,
                            child: BaseTextFormField(
                              labelText: context.l10n.couponNumber,
                              hintText: context.l10n.couponNumber,
                              controller: couponController,
                              onFieldSubmitted: (_) => searchSales(),
                            ),
                          ),
                          gapW12,
                          Expanded(
                            child: PrimaryButton(
                              text: context.l10n.search,
                              onPressed: searchSales,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          gapH8,
          Expanded(child: DailySalesResults(enterpriseCode: enterpriseCode)),
        ],
      ),
    );
  }
}
