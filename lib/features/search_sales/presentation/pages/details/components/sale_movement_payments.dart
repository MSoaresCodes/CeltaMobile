import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class SaleMovementPayments extends StatelessWidget {
  const SaleMovementPayments({super.key, required this.sale});
  final SaleMovementItemEntity sale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final payments = sale.paymentFinalizations ?? const [];
    return SliverList.builder(
      itemCount: payments.length,
      itemBuilder: (context, index) {
        final payment = payments[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(Sizes.p8),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                BaseRichText(
                  texts: [
                    BaseText.title(payment.finalization?.name ?? '-'),
                    if ((payment.quantityOfPortions ?? 0) > 1)
                      BaseText.title(
                        ' (${payment.quantityOfPortions}x)',
                        color: context.theme.primaryColor,
                      ),
                  ],
                ),
                TitleAndSubTitle(
                  title: l10n.total,
                  subTitle: payment.value,
                  subTitleIsPrice: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
