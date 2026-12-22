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
    final current = changeContext.asData?.value.context;
    final l10n = context.l10n;
    final session = changeContext.asData?.value;
    final replacementUnavailable = session?.replacementUnavailableReason;
    final newCovenant = session?.hasNewCovenant == true;
    final methods = {
      if (newCovenant)
        for (final m in session!.covenantMethods) m.id: m.description,
    };
    final method = useState<int?>(null);
    useEffect(() {
      method.value = methods.keys.singleOrNull;
      return null;
    }, [current?.customer?.id, current?.covenantId]);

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
            if (changeContext.hasError &&
                changeContext.error != PaymentChangeFailureCode.accessDenied &&
                changeContext.error !=
                    PaymentChangeFailureCode.movementNotFound)
              PrimaryTextButton(
                text: l10n.tryAgain,
                onPressed: () => ref.invalidate(provider),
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
            if (newCovenant && methods.isEmpty)
              PaymentErrorText(l10n.paymentNoCovenantMethod)
            else if (methods.length > 1)
              PaymentSelector(
                label: l10n.paymentMethod,
                selected: method.value,
                choices: methods,
                onChanged: (id) => method.value = id,
              ),
            if (current.groups.isNotEmpty) ...[
              gapH16,
              PrimaryButton(
                text: l10n.next,
                onPressed:
                    replacementUnavailable != null ||
                        (newCovenant && method.value == null)
                    ? null
                    : () => ref
                          .read(paymentChangeDraftControllerProvider.notifier)
                          .startPayments(covenantMethodId: method.value),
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
