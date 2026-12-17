import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/pages.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SaleMovementPaymentHeader extends ConsumerWidget {
  final int count;
  final PaymentChangeArgs? args;

  const SaleMovementPaymentHeader({
    super.key,
    required this.count,
    required this.args,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keep production read-only until payment reconciliation passes.
    final args = this.args;
    final allowed =
        kDebugMode &&
        args != null &&
        ref.watch(
          canAccessResourceStateControllerProvider(
            .generic,
            .changePayments,
          ).select((s) => s.asData?.value == true),
        );
    if (!allowed && count == 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: Sizes.p12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Sizes.p8,
        children: [
          BaseText.titleMedium(context.l10n.payments(count)),
          if (allowed)
            PrimaryTextButton(
              text: context.l10n.changePayments,
              isSmall: true,
              onPressed: () => showModalPage<void>(
                PaymentChangeScope(
                  args: args,
                  child: const _PaymentChangeEntry(),
                ),
                context,
              ),
            ),
        ],
      ),
    );
  }
}

class _PaymentChangeEntry extends ConsumerWidget {
  const _PaymentChangeEntry();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(paymentChangeContextControllerProvider);
    final current = session.asData?.value.context;
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(Sizes.p16),
      children: [
        if (session.isLoading)
          const Center(child: LoadingWidget())
        else if (current == null || !current.eligible)
          BaseText(l10n.salePaymentsReadOnly)
        else ...[
          BaseText.titleMedium(l10n.customerAndCovenant),
          gapH12,
          TitleAndSubTitle(
            title: l10n.customer,
            subTitle: current.customer?.name,
          ),
          for (final covenant in current.covenants)
            if (covenant.id == current.covenantId)
              TitleAndSubTitle(
                title: l10n.paymentCovenant,
                subTitle: covenant.name,
              ),
        ],
        gapH16,
        PrimaryTextButton(text: l10n.close, onPressed: () => context.pop()),
      ],
    );
  }
}
