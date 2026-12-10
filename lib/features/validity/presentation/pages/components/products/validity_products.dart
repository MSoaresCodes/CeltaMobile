import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
import 'package:celta_inventario/features/validity/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

part 'product_record_fields.dart';
part 'product_records_tile.dart';
part 'record_rows.dart';

class ValidityProducts extends ConsumerWidget {
  const ValidityProducts({super.key, required this.enterpriseCode});
  final int enterpriseCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchProvider = validitySearchControllerProvider(enterpriseCode);

    return Expanded(
      child: AsyncValueWidget(
        value: ref.watch(searchProvider),
        tryAgain: () => ref.invalidate(searchProvider),
        data: (records) {
          if (records.isEmpty) {
            if (!ref.read(searchProvider.notifier).hasSearched) {
              return const SizedBox.shrink();
            }

            return Center(
              child: Column(
                children: [
                  BaseText.error(context.l10n.noResultsFound),
                  PrimaryTextButton(
                    text: context.l10n.tryAgain,
                    onPressed: () => ref.invalidate(searchProvider),
                    platformIcon: const PlatformIcon(
                      cupertinoIcon: CupertinoIcons.refresh,
                      materialIcon: Icons.refresh,
                    ),
                  ),
                ],
              ),
            );
          }

          records.sort((a, b) => a.validityDate.compareTo(b.validityDate));

          final productGroups = groupBy(
            records,
            (record) => (record.productCode, record.productPackingCode),
          ).values.toList(growable: false);

          return ResponsiveListFlow(
            itemCount: productGroups.length,
            padding: const .only(bottom: Sizes.p100),
            itemBuilder: (context, groupIndex) {
              final productRecords = productGroups[groupIndex];
              final firstRecord = productRecords.first;

              return ValidityProductTile.recorded(
                enterpriseCode: enterpriseCode,
                key: PageStorageKey((
                  enterpriseCode,
                  firstRecord.productCode,
                  firstRecord.productPackingCode,
                )),
                records: productRecords,
              );
            },
          );
        },
      ),
    );
  }
}
