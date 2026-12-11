import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/localization/localization.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReplicationTypesWidget extends ConsumerWidget {
  final String plu;
  final int enterpriseCode;
  const ReplicationTypesWidget({
    super.key,
    required this.plu,
    required this.enterpriseCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availableReplications = ref.watch(
      uIStateControllerProvider(
        enterpriseCode,
        plu,
      ).select((s) => s.value?.availableReplications),
    );

    void onChanged(ReplicationTypes? replication) {
      ref
          .read(uIStateControllerProvider(enterpriseCode, plu).notifier)
          .updateValues(selectedReplication: replication);
    }

    return AsyncValueWidget(
      value: ref.watch(uIStateControllerProvider(enterpriseCode, plu)),
      tryAgain: () =>
          ref.invalidate(uIStateControllerProvider(enterpriseCode, plu)),
      data: (uiState) {
        return Column(
          children: [
            TitleWidget(title: context.l10n.replicationParameters),
            ...?availableReplications?.map((replication) {
              return RepaintBoundary(
                child: BaseCheckBox(
                  name: context.l10n.replicationTypeName(replication),
                  enabled:
                      uiState.selectedReplications.contains(replication) ==
                      true,
                  onChanged: (_) => onChanged(replication),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
