import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

part './product_title.dart';
part 'record_rows.dart';

class ValidityProducts extends ConsumerWidget {
  const ValidityProducts({super.key, required this.enterpriseCode});
  final int enterpriseCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchProvider = validitySearchControllerProvider(enterpriseCode);
    final canUpdate = ref.watch(
      canAccessResourceStateControllerProvider(.generic, .validityUpdate),
    );

    const padding = EdgeInsets.fromLTRB(Sizes.p8, 0, Sizes.p8, Sizes.p8);

    return Expanded(
      child: AsyncValueWidget(
        value: ref.watch(searchProvider),
        tryAgain: () => ref.invalidate(searchProvider),
        data: (records) {
          if (records.isEmpty) {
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

          final productGroups = groupBy(
            records,
            (record) => record.productCode,
          ).values.toList(growable: false);

          return ResponsiveListFlow(
            itemCount: productGroups.length,
            itemBuilder: (context, groupIndex) {
              final productRecords = productGroups[groupIndex];
              final firstRecord = productRecords.first;

              return ExpansionTile(
                key: PageStorageKey((enterpriseCode, firstRecord.productCode)),
                childrenPadding: padding,
                tilePadding: padding,
                title: _ProductTitle(
                  firstRecord: firstRecord,
                  totalQuantities: productRecords.fold(
                    0.0,
                    (p, e) => e.quantity + p,
                  ),
                ),
                subtitle: BaseText(firstRecord.observations ?? ''),
                children: [
                  for (
                    var productIndex = 0;
                    productIndex < productRecords.length;
                    productIndex++
                  ) ...[
                    if (canUpdate.value == true && productIndex == 0)
                      Align(
                        alignment: .centerRight,
                        child: PrimaryTextButton(
                          onPressed: () {
                            //TODO allow updating
                          },
                          text: context.l10n.change,
                          platformIcon: const PlatformIcon(
                            cupertinoIcon: CupertinoIcons.pencil,
                            materialIcon: Icons.edit,
                          ),
                        ),
                      ),
                    _RecordRows(
                      key: ValueKey(productRecords[productIndex].code),
                      item: productRecords[productIndex],
                      index: productIndex,
                      totalItemsLength: productRecords.length,
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}
