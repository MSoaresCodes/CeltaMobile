import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/validators/validators.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/extensions/extensions.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/payment_change/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

part 'components/payment_adjustment_editor.dart';
part 'components/payment_allocation_editor.dart';
part 'components/payment_current_summary.dart';
part 'components/payment_installments.dart';
part 'components/payment_schedule_fields.dart';

class PaymentFinancialPage extends ConsumerWidget {
  final ValueChanged<PaymentChangeDraftEntity> onReview;
  const PaymentFinancialPage({super.key, required this.onReview});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(paymentChangeDraftControllerProvider);
    final group = state?.activeGroup;
    final balance = group?.paymentBalanceCents ?? 0;
    if (state == null || group == null) return const SizedBox.shrink();
    final index = state.activeGroupIndex!;
    final controller = ref.read(paymentChangeDraftControllerProvider.notifier);
    final generation = ref.watch(paymentChangeEditorControllerProvider);
    final label = group.representation == PaymentChangeRepresentation.fiscal
        ? l.paymentWithoutRepresentation
        : l.paymentWithRepresentation;
    return Column(
      children: [
        if (state.draft.groups.length > 1)
          Row(
            children: [
              Expanded(child: BaseText.titleMedium(l.paymentFinancial)),
              if (state.draft.groups.length > 1)
                BaseText('${index + 1}/${state.draft.groups.length}'),
            ],
          ),
        Expanded(
          child: CustomScrollView(
            key: ValueKey(group.representation),
            slivers: [
              if (state.draft.groups.length > 1)
                SliverToBoxAdapter(child: BaseText.titleMedium(label)),
              const SliverToBoxAdapter(child: _PaymentCurrentSummary()),
              SliverToBoxAdapter(
                child: BaseText.titleMedium(l.paymentNewPayments),
              ),
              const SliverToBoxAdapter(child: _PaymentScheduleFields()),
              gapSliverH8,
              if (generation.hasError)
                SliverToBoxAdapter(
                  child: PaymentErrorText(
                    context.l10n.paymentFeedback(generation.error),
                  ),
                ),
              SliverToBoxAdapter(child: BaseText.titleMedium(l.paymentMethods)),
              const _PaymentInstallments(),
              if (index > 0)
                SliverToBoxAdapter(
                  child: PrimaryTextButton(
                    text:
                        state.draft.groups[index - 1].representation ==
                            PaymentChangeRepresentation.fiscal
                        ? l.paymentWithoutRepresentation
                        : l.paymentWithRepresentation,
                    onPressed: () => controller.openGroup(index - 1),
                  ),
                ),

              if (group.portions.length > 2 &&
                  state.activeDueCents != null &&
                  balance != 0)
                SliverToBoxAdapter(
                  child: PaymentErrorText(
                    balance > 0 ? l.paymentRemaining : l.paymentExcess,
                    cents: balance.abs(),
                  ),
                ),
              if (index + 1 < state.draft.groups.length)
                SliverToBoxAdapter(
                  child: PrimaryButton(
                    text: l.paymentNextGroup,
                    onPressed:
                        !generation.isLoading &&
                            (state.activeDueCents == null || group.fullyPaid)
                        ? () => controller.openGroup(index + 1)
                        : null,
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: PrimaryButton(
                    text: l.paymentReview,
                    onPressed:
                        !generation.isLoading &&
                            (state.groupsNeedingRecalculation.isNotEmpty ||
                                state.draft.groups.every((g) => g.fullyPaid))
                        ? () async {
                            final preview = await ref
                                .read(
                                  paymentChangeEditorControllerProvider
                                      .notifier,
                                )
                                .prepareReview();
                            if (context.mounted && preview != null) {
                              onReview(preview);
                            }
                          }
                        : null,
                  ),
                ),
              SliverToBoxAdapter(
                child: PrimaryTextButton(
                  color: Colors.red,
                  text: l.cancel,
                  onPressed: () => context.pop(),
                ),
              ),
              gapSliverH12,
            ],
          ),
        ),
      ],
    );
  }
}
