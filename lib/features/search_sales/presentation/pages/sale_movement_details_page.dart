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
                          title: l10n.saleFiscalType,
                          subTitle: sale.fiscalNoteType?.name,
                        ),
                        TitleAndSubTitle(
                          title: l10n.customer,
                          subTitle: sale.customer?.name,
                        ),
                        TitleAndSubTitle(
                          title: l10n.salesperson,
                          subTitle: sale.seller?.name,
                        ),
                        TitleAndSubTitle(
                          title: l10n.netTotal,
                          subTitle: money(sale.totalLiquid),
                        ),
                        if (sale.isCancelled case final cancelled?)
                          TitleAndSubTitle(
                            title: l10n.saleStatus,
                            subTitle: cancelled
                                ? l10n.saleCancelled
                                : l10n.saleNotCancelled,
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
                          TitleAndSubTitle(
                            title: l10n.saleCancellationReason,
                            subTitle: sale.motiveCancellation,
                          ),
                        ],
                        if (sale.products case final products?) ...[
                          gapH12,
                          BaseText.title(l10n.products),
                          for (final item in products) ...[
                            const Divider(),
                            TitleAndSubTitle(
                              title: l10n.name,
                              subTitle: item.product?.name,
                            ),
                            TitleAndSubTitle(
                              title: l10n.code,
                              subTitle: item.product?.plu,
                            ),
                            TitleAndSubTitle(
                              title: l10n.quantity,
                              subTitle: item.quantity?.toString(),
                            ),
                            TitleAndSubTitle(
                              title: l10n.price,
                              subTitle: money(item.unitValue),
                            ),
                            TitleAndSubTitle(
                              title: l10n.discount,
                              subTitle: money(item.totalDiscounts),
                            ),
                            TitleAndSubTitle(
                              title: l10n.total,
                              subTitle: money(item.totalBrute),
                            ),
                            TitleAndSubTitle(
                              title: l10n.netTotal,
                              subTitle: money(item.totalLiquid),
                            ),
                          ],
                        ],
                        if (sale.paymentFinalizations case final payments?) ...[
                          gapH12,
                          BaseText.title(l10n.payment),
                          for (final payment in payments) ...[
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
                      ],
                    ),
            ),
    );
  }
}
