import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/payment_change/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

part 'components/payment_change_customer_search.dart';
part 'components/payment_change_internal_customer.dart';

class PaymentChangeCustomerPage extends HookConsumerWidget {
  const PaymentChangeCustomerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = paymentChangeContextControllerProvider;
    final changeContext = ref.watch(provider);
    final l10n = context.l10n;
    final session = changeContext.asData?.value;
    final current = session?.context;
    final replacementUnavailable = session?.replacementUnavailableReason;
    final canReload = switch (changeContext.error) {
      PaymentChangeFailureCode(stopsEditing: true) => false,
      _ => true,
    };
    const pagePadding = EdgeInsets.all(Sizes.p12);

    return Padding(
      padding: pagePadding,
      child: ListView(
        children: [
          BaseText.titleMedium(
            current?.covenants.isNotEmpty == true
                ? l10n.customerAndCovenant
                : l10n.customer,
          ),
          if (changeContext.isLoading)
            const Center(child: LoadingWidget())
          else if (current == null || !current.eligible) ...[
            PaymentErrorText(
              changeContext.hasError
                  ? paymentFeedback(context, changeContext.error)
                  : paymentFeedback(context, current?.reason),
            ),
            if (canReload)
              PrimaryTextButton(
                text: changeContext.hasError ? l10n.tryAgain : l10n.reload,
                onPressed: () => ref.read(provider.notifier).reload(),
              ),
          ] else ...[
            if (changeContext.requireValue.validationFailure != null) ...[
              PaymentErrorText(l10n.paymentSaleChanged),
              gapH8,
            ],
            if (changeContext.requireValue.selectionFailure
                case final failure?) ...[
              PaymentErrorText(paymentFeedback(context, failure)),
              gapH8,
            ],
            if (replacementUnavailable != null) ...[
              PaymentErrorText(
                paymentFeedback(context, replacementUnavailable),
              ),
              PrimaryTextButton(
                text: l10n.reload,
                onPressed: () => ref.read(provider.notifier).reload(),
              ),
              gapH8,
            ],
            TitleAndSubTitle(
              title: l10n.customer,
              subTitle: current.customer?.name,
            ),
            if (current.canChangeCustomer == true)
              PrimaryTextButton(
                text: l10n.changePaymentCustomer,
                onPressed: () {
                  showModalPage(
                    UncontrolledProviderScope(
                      container: ProviderScope.containerOf(
                        context,
                        listen: false,
                      ),
                      child: _PaymentChangeCustomerSearch(
                        enterpriseId: current.enterpriseId,
                        onSelected: (id, covenantId) {
                          ref
                              .read(provider.notifier)
                              .selectCustomer(id, covenantId: covenantId);
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    context,
                  );
                },
              ),
            if (current.covenants.isNotEmpty) ...[
              gapH16,
              BaseText.titleMedium(l10n.paymentCovenant),
              BaseRadio<int?>(
                name: l10n.paymentNoCovenant,
                value: null,
                groupValue: current.covenantId,
                onChanged: (_) {
                  if (current.covenantId != null) {
                    ref.read(provider.notifier).selectCovenant(null);
                  }
                },
              ),
              for (final covenant in current.covenants)
                BaseRadio<int?>(
                  name: covenant.name,
                  value: covenant.id,
                  groupValue: current.covenantId,
                  onChanged: (_) {
                    if (current.covenantId != covenant.id) {
                      ref.read(provider.notifier).selectCovenant(covenant.id);
                    }
                  },
                ),
            ],
            if (current.groups.isNotEmpty) ...[
              gapH16,
              PrimaryButton(
                text: l10n.next,
                onPressed: session?.startConditionId != null
                    ? () => ref
                          .read(paymentChangeDraftControllerProvider.notifier)
                          .startPayments()
                    : null,
              ),
            ],
          ],
          gapH16,
          PrimaryTextButton(
            text: l10n.cancel,
            onPressed: context.pop,
            color: Colors.red,
          ),
        ],
      ),
    );
  }
}
