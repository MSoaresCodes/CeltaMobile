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
  const PaymentReviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref
        .watch(paymentChangeContextControllerProvider)
        .requireValue;
    final state = ref.watch(paymentChangeDraftControllerProvider)!;
    final save = ref.watch(paymentChangeSaveControllerProvider);
    final preview = ref
        .watch(paymentChangePreviewControllerProvider)
        .requireValue!;
    final password = useTextEditingController(text: state.password);
    final query = state.detailsQuery;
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
    final passwordEntered = useListenableSelector(
      password,
      () => password.text.isNotEmpty,
    );
    final error = attempted.value ? save.error : null;
    final proposed = PaymentReview(session.context, preview);
    final challenge =
        (session.context.customer?.hasPassword == true &&
            proposed.covenantCents > 0) ||
        error == PaymentChangeFailureCode.passwordRequired ||
        error == PaymentChangeFailureCode.invalidPassword;
    final ready = proposed.hasChangesFrom(session.original);

    void submit() {
      if (!ready || (challenge && password.text.isEmpty)) {
        return;
      }
      attempted.value = true;
      final secret = challenge ? password.text : null;
      password.clear();
      ref
          .read(paymentChangeDraftControllerProvider.notifier)
          .updateReviewInput(password: '');
      ref
          .read(paymentChangeSaveControllerProvider.notifier)
          .save(
            reviewedDraft: ref.read(paymentChangeDraftControllerProvider)!,
            detailsQuery: query,
            customerPassword: secret,
          );
    }

    return SingleChildScrollView(
      controller: scroll,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText.titleMedium(l.paymentReview),
          _PaymentReviewSummary(
            title: l.paymentOriginal,
            review: PaymentReview.original(session.original),
          ),

          _PaymentReviewSummary(
            title: l.paymentErpDates,
            review: proposed,
            originalGroups: session.original.groups,
          ),
          gapH12,
          if (error != null)
            PaymentErrorText(context.l10n.paymentFeedback(error)),
          if (challenge)
            BaseTextFormField(
              controller: password,
              labelText: l.paymentPassword,
              obscureText: true,
              onChanged: (value) => ref
                  .read(paymentChangeDraftControllerProvider.notifier)
                  .updateReviewInput(password: value),
              autofocus: true,
              maxLength: null,
              maxLines: 1,
            ),
          gapH12,
          PrimaryButton(
            text: l.confirm,
            onPressed: ready && (!challenge || passwordEntered) ? submit : null,
          ),
          gapH8,
          PrimaryTextButton(
            text: l.cancel,
            onPressed: context.pop,
            color: Colors.red,
          ),
        ],
      ),
    );
  }
}
