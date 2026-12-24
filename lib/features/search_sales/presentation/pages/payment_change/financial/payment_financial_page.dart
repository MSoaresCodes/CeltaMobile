import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/validators/validators.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/extensions/extensions.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/payment_change/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

part 'components/payment_adjustment_button.dart';
part 'components/payment_allocation_editor.dart';
part 'components/payment_current_summary.dart';
part 'components/payment_group_view.dart';
part 'components/payment_installments.dart';
part 'components/payment_schedule_fields.dart';
part 'payment_installments_page.dart';

class PaymentFinancialPage extends ConsumerWidget {
  final VoidCallback onCancel;
  const PaymentFinancialPage({super.key, required this.onCancel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(paymentChangeDraftControllerProvider);
    if (state == null || !state.canAllocate) return const SizedBox.shrink();
    final group = state.activeGroup!;
    final balance = group.paymentBalanceCents;
    final hasNext = state.activePosition!.code + 1 < state.draft.groups.length;
    final preview = ref.watch(paymentChangePreviewControllerProvider);
    final editor = ref.watch(paymentChangeEditorControllerProvider);
    final error = preview.error ?? editor.error;
    return _PaymentGroupView(
      onCancel: onCancel,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BaseText.titleMedium(l.paymentMethods),
              PaymentMoney(l.paymentNetDue, group.dueCents),
              PaymentMoney(l.paymentEntered, group.paidCents),
              if (balance != 0)
                PaymentErrorText(
                  balance > 0 ? l.paymentRemaining : l.paymentExcess,
                  cents: balance.abs(),
                ),
              gapH8,
            ],
          ),
        ),
        const _PaymentInstallments(),
        if (error != null)
          SliverToBoxAdapter(child: PaymentErrorText(l.paymentFeedback(error))),
        SliverToBoxAdapter(
          child: hasNext
              ? PrimaryButton(
                  text: l.paymentNextGroup,
                  onPressed: group.fullyPaid
                      ? () => ref
                            .read(paymentChangeDraftControllerProvider.notifier)
                            .openGroup(.second)
                      : null,
                )
              : PrimaryButton(
                  text: l.paymentReview,
                  onPressed:
                      state.schedulesReady &&
                          state.totalsMatch &&
                          !preview.isLoading &&
                          !editor.isLoading
                      ? ref
                            .read(
                              paymentChangeEditorControllerProvider.notifier,
                            )
                            .prepareReview
                      : null,
                ),
        ),
      ],
    );
  }
}
