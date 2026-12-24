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

part 'components/payment_adjustment_editor.dart';
part 'components/payment_allocation_editor.dart';
part 'components/payment_current_summary.dart';
part 'components/payment_installments.dart';
part 'components/payment_schedule_fields.dart';

class PaymentFinancialPage extends ConsumerWidget {
  const PaymentFinancialPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final draftState = ref.watch(paymentChangeDraftControllerProvider);
    final group = draftState?.activeGroup;
    final balance = group?.paymentBalanceCents ?? 0;
    if (draftState == null || group == null) return const SizedBox.shrink();
    final index = draftState.activePosition!.code;
    final controller = ref.read(paymentChangeDraftControllerProvider.notifier);
    final generation = ref.watch(paymentChangeEditorControllerProvider);
    final previewError = ref.watch(
      paymentChangePreviewControllerProvider.select((s) => s.error),
    );
    final label = group.representation == PaymentChangeRepresentation.fiscal
        ? l.paymentWithoutRepresentation
        : l.paymentWithRepresentation;
    return Column(
      children: [
        if (draftState.draft.groups.length > 1)
          Row(
            children: [
              Expanded(child: BaseText.titleMedium(l.paymentFinancial)),
              if (draftState.draft.groups.length > 1)
                BaseText('${index + 1}/${draftState.draft.groups.length}'),
            ],
          ),
        Expanded(
          child: CustomScrollView(
            key: ValueKey(group.representation),
            slivers: [
              if (draftState.draft.groups.length > 1)
                SliverToBoxAdapter(child: BaseText.titleMedium(label)),
              const SliverToBoxAdapter(child: _PaymentCurrentSummary()),
              SliverToBoxAdapter(
                child: BaseText.titleMedium(l.paymentNewPayments),
              ),
              SliverToBoxAdapter(
                key: ValueKey(draftState.step),
                child: const _PaymentScheduleFields(),
              ),
              gapSliverH8,
              if (previewError != null || generation.hasError)
                SliverToBoxAdapter(
                  child: PaymentErrorText(
                    context.l10n.paymentFeedback(
                      previewError ?? generation.error,
                    ),
                  ),
                ),
              if (draftState.canAllocate) ...[
                SliverToBoxAdapter(
                  child: BaseText.titleMedium(l.paymentMethods),
                ),
                const _PaymentInstallments(),
              ],
              if (index > 0)
                SliverToBoxAdapter(
                  child: PrimaryTextButton(
                    text:
                        draftState.draft.groups[index - 1].representation ==
                            PaymentChangeRepresentation.fiscal
                        ? l.paymentWithoutRepresentation
                        : l.paymentWithRepresentation,
                    onPressed: () => controller.openGroup(.first),
                  ),
                ),

              if (draftState.canAllocate &&
                  group.portions.length > 2 &&
                  draftState.activeDueCents != null &&
                  balance != 0)
                SliverToBoxAdapter(
                  child: PaymentErrorText(
                    balance > 0 ? l.paymentRemaining : l.paymentExcess,
                    cents: balance.abs(),
                  ),
                ),
              if (draftState.canAllocate &&
                  index + 1 < draftState.draft.groups.length)
                SliverToBoxAdapter(
                  child: PrimaryButton(
                    text: l.paymentNextGroup,
                    onPressed: group.fullyPaid
                        ? () => controller.openGroup(.second)
                        : null,
                  ),
                )
              else if (draftState.canAllocate)
                SliverToBoxAdapter(
                  child: PrimaryButton(
                    text: l.paymentReview,
                    onPressed:
                        draftState.schedulesReady && draftState.totalsMatch
                        ? () async {
                            await ref
                                .read(
                                  paymentChangeEditorControllerProvider
                                      .notifier,
                                )
                                .prepareReview();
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
