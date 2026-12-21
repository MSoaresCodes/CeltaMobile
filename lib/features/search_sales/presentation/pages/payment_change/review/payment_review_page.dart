import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/payment_change/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

part 'components/payment_review_summary.dart';

class PaymentReviewPage extends HookConsumerWidget {
  final SaleMovementQuery query;
  final TextEditingController password;
  const PaymentReviewPage({
    required this.password,
    super.key,
    required this.query,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref
        .watch(paymentChangeContextControllerProvider)
        .requireValue;
    final state = ref.watch(paymentChangeDraftControllerProvider)!;
    final save = ref.watch(paymentChangeSaveControllerProvider);
    final attempted = useState(false);

    final scroll = useScrollController();
    ref.listen(paymentChangeSaveControllerProvider, (_, next) {
      if (!next.hasError) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && scroll.hasClients) {
          scroll.jumpTo(scroll.position.maxScrollExtent);
        }
      });
    });
    final l = context.l10n;
    final hasPassword = useListenableSelector(
      password,
      () => password.text.isNotEmpty,
    );
    final error = attempted.value ? save.error : null;
    final challenge =
        error == PaymentChangeFailureCode.passwordRequired ||
        error == PaymentChangeFailureCode.invalidPassword;
    final proposed = PaymentReview(session.context, state.draft);
    final invalidMethods = proposed.hasInvalidMethods;
    final missingCovenant =
        session.hasNewCovenant && proposed.covenantCents == 0;
    final totalsMatch = state.totalsMatch;
    final ready =
        proposed.hasChangesFrom(session.original) &&
        !invalidMethods &&
        !missingCovenant &&
        totalsMatch;

    void submit() {
      if (save.isLoading || !ready || (challenge && password.text.isEmpty)) {
        return;
      }
      attempted.value = true;
      final secret = challenge ? password.text : null;
      password.clear();
      ref
          .read(paymentChangeSaveControllerProvider.notifier)
          .save(
            reviewedDraft: state,
            detailsQuery: query,
            customerPassword: secret,
          );
    }

    return SingleChildScrollView(
      controller: scroll,
      padding: const EdgeInsets.all(Sizes.p12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText.titleMedium(l.paymentReview),
          _PaymentReviewSummary(
            title: l.paymentOriginal,
            review: PaymentReview.original(session.original),
          ),

          _PaymentReviewSummary(
            title: l.paymentProposed,
            review: proposed,
            originalGroups: session.original.groups,
            outdated: state.groupsNeedingRecalculation,
          ),
          gapH12,
          if (!totalsMatch) PaymentErrorText(l.paymentCheckTotals),
          if (missingCovenant) PaymentErrorText(l.paymentMissingCovenantAmount),
          if (invalidMethods) PaymentErrorText(l.paymentCheckMethod),
          if (error != null) PaymentErrorText(paymentFeedback(context, error)),
          if (challenge)
            BaseTextFormField(
              controller: password,
              labelText: l.paymentPassword,
              obscureText: true,
              autofocus: true,
              maxLength: null,
              maxLines: 1,
              enabled: !save.isLoading,
            ),
          gapH12,
          PrimaryButton(
            text: l.paymentConfirmSave,
            isLoading: save.isLoading,
            onPressed: ready && !save.isLoading && (!challenge || hasPassword)
                ? submit
                : null,
          ),
          PrimaryTextButton(
            text: l.cancel,
            onPressed: save.isLoading ? null : () => context.pop(),
          ),
        ],
      ),
    );
  }
}
