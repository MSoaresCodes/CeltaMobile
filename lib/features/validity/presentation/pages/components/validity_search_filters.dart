import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/commom_widgets/product_item/properties/properties.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/validity/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ValiditySearchFilters extends HookConsumerWidget {
  const ValiditySearchFilters({super.key, required this.enterpriseCode});

  final int enterpriseCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final startDate = useState<DateTime?>(now);
    final lastDayOfNextMonth = DateTime(now.year, now.month + 2, 0).day;
    final endDay = now.day <= lastDayOfNextMonth ? now.day : lastDayOfNextMonth;
    final endDate = useState<DateTime?>(
      DateTime(now.year, now.month + 1, endDay),
    );
    final product = useState<ProductEntity?>(null);
    final l10n = context.l10n;
    final expansibleController = useExpansibleController();

    final searchProvider = validitySearchControllerProvider(enterpriseCode);

    Future<void> selectDate({required bool isStart}) async {
      final field = isStart ? startDate : endDate;
      final date = await GetNewDate.get(
        context: context,
        insertHoursAndMinutes: false,
        currentSelectedDate: field.value ?? DateTime.now(),
        minimumDate: DateTime(2000),
        maximumDate: DateTime(2100, 12, 31),
      );
      if (context.mounted && date != null) {
        field.value = DateUtils.dateOnly(date);
      }
    }

    final selectedProduct = product.value;
    final hasRequiredDates = startDate.value != null && endDate.value != null;

    ref.listen(searchProvider, (previous, next) {
      if (previous?.isLoading == true &&
          !next.isLoading &&
          next.hasValue &&
          !next.hasError &&
          ref.read(searchProvider.notifier).hasSearched) {
        expansibleController.collapse();
      }
    });

    return ExpansionTile(
      title: BaseText(l10n.filter),
      controller: expansibleController,
      initiallyExpanded: true,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: .stretch,
            children: [
              Expanded(
                child: OutlinedButton(
                  //TODO create secondary button
                  onPressed: () => selectDate(isStart: true),
                  child: BaseText(
                    [
                      l10n.startDate2,
                      if (startDate.value case final date?) date.formatDate(),
                    ].join(' '),
                    textAlign: .center,
                  ),
                ),
              ),
              gapW8,
              Expanded(
                child: OutlinedButton(
                  onPressed: () => selectDate(isStart: false),
                  child: BaseText(
                    [
                      l10n.endDate2,
                      if (endDate.value case final date?) date.formatDate(),
                    ].join(' '),
                    textAlign: .center,
                  ),
                ),
              ),
            ],
          ),
        ),
        gapH8,
        BaseListTile(
          title: selectedProduct == null
              ? BaseText(l10n.selectProduct)
              : NameAndPacking(product: selectedProduct),
          contentPadding: .zero,
          trailing: Row(
            mainAxisSize: .min,
            mainAxisAlignment: .end,
            children: [
              const PlatformIcon(
                materialIcon: Icons.search,
                cupertinoIcon: CupertinoIcons.search,
              ),
              if (product.value != null)
                PrimaryIconButton(
                  onPressed: () => product.value = null,
                  icon: const PlatformIcon(
                    cupertinoIcon: CupertinoIcons.xmark,
                    materialIcon: Icons.close,
                    color: Colors.red,
                  ),
                ),
            ],
          ),
          onTap: () async {
            final selected = await showModalPage<ProductEntity>(
              ValidityProductPicker(enterpriseCode: enterpriseCode),
              context,
            );
            if (context.mounted && selected != null) product.value = selected;
          },
        ),
        gapH8,
        Consumer(
          builder: (_, ref, _) {
            final isSearching = ref.watch(
              searchProvider.select((s) => s.isLoading),
            );
            final controller = ref.read(searchProvider.notifier);
            final showResults = controller.hasSearched;

            return PrimaryButton(
              text: l10n.search,
              isLoading: showResults && isSearching,
              onPressed: !hasRequiredDates
                  ? null
                  : () => controller.search(
                      BSFValiditySearchCriteriaEntity(
                        enterpriseCode: enterpriseCode,
                        initialValidityDate: startDate.value,
                        finalValidityDate: endDate.value,
                        productPackingCodes:
                            switch (selectedProduct?.ProductPackingCode) {
                              final code? => [code],
                              null => null,
                            },
                      ),
                    ),
            );
          },
        ),
        gapH8,
      ],
    );
  }
}
