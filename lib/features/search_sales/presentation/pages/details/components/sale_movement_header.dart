import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class SaleMovementHeader extends StatelessWidget {
  const SaleMovementHeader({super.key, required this.sale});
  final SaleMovementItemEntity sale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: .start,
      children: [
        TitleAndSubTitle(title: l10n.document, subTitle: sale.documentNumber),
        TitleAndSubTitle(
          title: l10n.date,
          subTitle: sale.dateHourOfBilling?.formatDate(
            DateFormatType.ddMMyyyyHHmm,
          ),
        ),
        TitleAndSubTitle(
          title: l10n.saleCashRegister,
          subTitle: sale.cashierNumber,
        ),
        TitleAndSubTitle(title: l10n.customer, subTitle: sale.customer?.name),
        if (sale.seller?.name?.isNotEmpty ?? false)
          TitleAndSubTitle(
            title: l10n.salesperson,
            subTitle: sale.seller?.name,
          ),
        TitleAndSubTitle(
          title: l10n.netTotal,
          subTitle: sale.totalLiquid.toString().toBrl(),
        ),
        if (sale.isCancelled == true) ...[
          TitleAndSubTitle(
            title: l10n.saleCancellationTime,
            subTitle: sale.dateHourOfCancellation?.formatDate(
              DateFormatType.ddMMyyyyHHmm,
            ),
          ),
          TitleAndSubTitle(
            title: l10n.saleCancellationUser,
            subTitle: sale.userCancellation,
          ),
          if (sale.motiveCancellation?.isNotEmpty ?? false)
            TitleAndSubTitle(
              title: l10n.saleCancellationReason,
              subTitle: sale.motiveCancellation,
            ),
        ],
      ],
    );
  }
}
