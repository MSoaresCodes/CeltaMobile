import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SaleMovementDetailsPage extends ConsumerWidget {
  final SaleMovementQuery? query;

  const SaleMovementDetailsPage({super.key, required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = this.query;
    final provider = query == null ? null : saleMovementDetailsProvider(query);
    final l10n = context.l10n;
    String? money(double? value) => value?.toString().toBrl();

    return BaseScaffold(
      isScrollable: false,
      padding: const EdgeInsets.all(Sizes.p12),
      appBar: BaseAppBar(
        title: l10n.saleMovementDetails,
        selectedEnterpriseCode: query?.enterpriseId,
      ),
      body: provider == null
          ? Center(child: BaseText(l10n.noSalesFound))
          : AsyncValueWidget(
              value: ref.watch(provider),
              tryAgain: () => ref.invalidate(provider),
              data: (sale) => sale == null
                  ? Center(child: BaseText(l10n.noSalesFound))
                  : ListView(
                      children: [
                        TitleAndSubTitle(
                          title: l10n.document,
                          subTitle: sale.documentNumber,
                        ),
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
                        TitleAndSubTitle(
                          title: l10n.customer,
                          subTitle: sale.customer?.name,
                        ),
                        if (sale.seller?.name?.isNotEmpty ?? false)
                          TitleAndSubTitle(
                            title: l10n.salesperson,
                            subTitle: sale.seller?.name,
                          ),
                        TitleAndSubTitle(
                          title: l10n.netTotal,
                          subTitle: money(sale.totalLiquid),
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

                        if (sale.paymentFinalizations?.isNotEmpty ?? false) ...[
                          gapH12,
                          BaseText.title(l10n.payment),
                          for (final payment in sale.paymentFinalizations!) ...[
                            const Divider(),
                            TitleAndSubTitle(
                              title: l10n.paymentMethod,
                              subTitle: payment.finalization?.name,
                            ),
                            TitleAndSubTitle(
                              title: l10n.total,
                              subTitle: money(payment.value),
                            ),
                            TitleAndSubTitle(
                              title: l10n.installments,
                              subTitle: payment.quantityOfPortions?.toString(),
                            ),
                            TitleAndSubTitle(
                              title: l10n.salePaymentDueDate,
                              subTitle: payment.dateOfExpiration?.formatDate(),
                            ),
                          ],
                        ],
                        if (sale.products case final products?) ...[
                          gapH12,
                          BaseText.title(l10n.products),
                          for (final item in products) ...[
                            const Divider(),
                            BaseRichText(
                              texts: [
                                if (item.product?.plu case final plu?)
                                  BaseText.title(
                                    '[$plu] ',
                                    color: context.theme.primaryColor,
                                  ),
                                if (item.product?.name case final name?)
                                  BaseText.title('$name '),
                                if ((item
                                            .product
                                            ?.packingAbbreviation
                                            ?.isNotEmpty ??
                                        false) &&
                                    item.product?.packingQuantity != null)
                                  BaseText.title(
                                    '(${item.product!.packingAbbreviation} ${item.product!.packingQuantity.toString().toBrl(3, true)})',
                                    color: context.theme.colorScheme.secondary,
                                  ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: .spaceBetween,
                              children: [
                                _ProductInfoLine(
                                  title: l10n.quantityShort,
                                  columnCrossAlignment: .start,
                                  value: item.quantity.toString().toBrl(
                                    3,
                                    true,
                                  ),
                                ),
                                _ProductInfoLine(
                                  title: l10n.price,
                                  columnCrossAlignment: .center,
                                  value: money(item.unitValue) ?? '-',
                                  isPrice: true,
                                ),
                                if ((item.totalDiscounts ?? 0) > 0)
                                  _ProductInfoLine(
                                    title: l10n.discount,
                                    columnCrossAlignment: .center,
                                    value: money(item.totalDiscounts) ?? '-',
                                    isPrice: true,
                                  ),
                                _ProductInfoLine(
                                  columnCrossAlignment: .end,
                                  title: l10n.total,
                                  value: money(item.totalLiquid) ?? '-',
                                  isPrice: true,
                                ),
                              ],
                            ),
                          ],
                        ],
                      ],
                    ),
            ),
    );
  }
}

class _ProductInfoLine extends StatelessWidget {
  const _ProductInfoLine({
    required this.title,
    required this.value,
    required this.columnCrossAlignment,
    this.isPrice = false,
  });
  final String title;
  final String value;
  final bool isPrice;
  final CrossAxisAlignment columnCrossAlignment;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Column(
        crossAxisAlignment: columnCrossAlignment,
        children: [
          FittedBox(
            child: Row(
              mainAxisAlignment: switch (columnCrossAlignment) {
                .end => .end,
                .start => .start,
                _ => .center,
              },
              children: [
                BaseText.title(title, color: context.theme.disabledColor),
                if (isPrice) BaseText.caption(' R\$'),
              ],
            ),
          ),
          BaseText(value),
        ],
      ),
    );
  }
}
