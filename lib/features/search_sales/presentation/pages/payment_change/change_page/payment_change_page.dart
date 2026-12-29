import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/presentation/controllers/enterprises/enterprises.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/details/components/components.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/payment_change/components/components.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/payment_change/customer/customer.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/payment_change/financial/payment_financial_page.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/payment_change/review/payment_review_page.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

part 'components/payment_change_flow.dart';
part 'components/payment_change_steps.dart';
part 'components/payment_receipt_panel.dart';

class PaymentChangePage extends ConsumerWidget {
  final SaleMovementQuery? query;
  final PaymentReceiptInput? receipt;
  const PaymentChangePage({super.key, required this.query, this.receipt});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BaseScaffold(
      isScrollable: false,
      resizeToAvoidBottomInset: true,
      appBar: BaseAppBar(
        title: context.l10n.changePayments,
        selectedEnterpriseCode: query?.enterpriseId,
      ),
      body: Center(
        child: SizedBox(
          width: Breakpoint.desktop,
          child: Consumer(
            builder: (_, ref, _) {
              final query = this.query;
              if (query == null) {
                return Center(
                  child: PaymentErrorText(context.l10n.noSalesFound),
                );
              }
              final access = ref.watch(
                canAccessResourceStateControllerProvider(
                  .generic,
                  .changePayments,
                ),
              );
              if (access.hasError || access.value != true) {
                if (access.isLoading) {
                  return const Center(child: LoadingWidget());
                }
                return Center(
                  child: PaymentErrorText(context.l10n.userLacksPermission),
                );
              }

              final details = saleMovementDetailsProvider(query);
              final result = ref.watch(details);
              final checking = access.isLoading || result.isLoading;
              return AsyncValueWidget(
                value: result.isLoading && result.hasValue && !result.hasError
                    ? AsyncData(result.value)
                    : result,
                tryAgain: () => ref.invalidate(details),
                errorBuilder: (error) =>
                    PaymentErrorText(context.l10n.paymentFeedback(error)),
                data: (sale) {
                  if (sale == null ||
                      sale.isCancelled == true ||
                      sale.id == null ||
                      sale.id != query.movementId ||
                      sale.enterpriseId != query.enterpriseId) {
                    return Center(
                      child: PaymentErrorText(
                        sale?.isCancelled == true
                            ? context.l10n.paymentSaleCancelled
                            : context.l10n.noSalesFound,
                      ),
                    );
                  }
                  final args = (
                    enterpriseId: query.enterpriseId,
                    movementId: sale.id!,
                  );
                  // Keep the scoped draft mounted but inaccessible during a recheck.
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Visibility(
                        visible: !checking,
                        maintainState: true,
                        maintainAnimation: true,
                        child: ProviderScope(
                          key: ValueKey((args, receipt)),
                          overrides: [
                            paymentChangeArgsProvider.overrideWithValue(args),
                            paymentChangeDraftControllerProvider.overrideWith(
                              () => PaymentChangeDraftController(
                                detailsQuery: query,
                              ),
                            ),
                          ],
                          child: _PaymentChangeFlow(
                            query: query,
                            receipt: receipt,
                          ),
                        ),
                      ),
                      if (checking) const Center(child: LoadingWidget()),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
