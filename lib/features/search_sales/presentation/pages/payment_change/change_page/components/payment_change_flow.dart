part of '../payment_change_page.dart';

class _PaymentChangeFlow extends HookConsumerWidget {
  final SaleMovementQuery query;
  const _PaymentChangeFlow({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.observeLoading([paymentChangeEditorControllerProvider]);
    final preview = useState<PaymentChangeDraftEntity?>(null);
    ref.listen(
      paymentChangeDraftControllerProvider,
      (_, _) => preview.value = null,
    );
    final session = ref.watch(paymentChangeContextControllerProvider);
    final index = ref.watch(
      paymentChangeDraftControllerProvider.select((s) => s?.activeGroupIndex),
    );
    final saving = ref.watch(
      paymentChangeSaveControllerProvider.select((s) => s.isLoading),
    );
    ref.listen(paymentChangeSaveControllerProvider, (_, next) {
      if (next.isLoading) return;
      if (next.asData?.value != null) {
        showToastMessage(context.l10n.paymentSaved);
        context.pop();
        return;
      }
      final error = next.error;
      if (error == PaymentChangeFailureCode.movementNotFound) {
        ref.invalidate(saleMovementDetailsProvider(query));
      }
      if (error
          case PaymentChangeBlockReason() ||
              PaymentChangeFailureCode(reloadsAfterSaveFailure: true)) {
        preview.value = null;
        showAlertDialog(
          context: context,
          title: context.l10n.changePayments,
          contentWidget: PaymentErrorText(
            error is PaymentChangeFailureCode && error.requiresSaveRecheck
                ? context.l10n.paymentCheckSale
                : context.l10n.paymentFeedback(error),
          ),
        );
      }
    });

    final editing =
        !session.isLoading &&
        session.asData?.value.context.eligible == true &&
        session.asData?.value.replacementUnavailableReason == null &&
        index != null;
    final step = !editing
        ? _PaymentStep.customer
        : preview.value != null
        ? _PaymentStep.review
        : _PaymentStep.payments;

    final password = useTextEditingController(keys: [step]);
    final generating =
        step == _PaymentStep.payments &&
        ref.watch(
          paymentChangeEditorControllerProvider.select((s) => s.isLoading),
        );

    Future<void> goBackTo(_PaymentStep target) async {
      if (target.index >= step.index || saving || generating) return;
      if (password.text.isNotEmpty) {
        final leave = await showAlertDialog(
          context: context,
          title: context.l10n.paymentLeaveReview,
          content: context.l10n.paymentPasswordDiscard,
          cancelActionText: context.l10n.cancel,
          defaultActionText: context.l10n.continueAction,
        );
        if (!context.mounted || leave != true) return;
      }
      preview.value = null;
      if (target == _PaymentStep.customer) {
        ref.read(paymentChangeDraftControllerProvider.notifier).openGroup(null);
      }
    }

    Future<void> closePage() async {
      if (ref.read(paymentChangeSaveControllerProvider).isLoading) return;
      final selection = ref.read(paymentChangeContextControllerProvider).value;
      final original = selection?.original;
      final draftChanged =
          ref.read(paymentChangeDraftControllerProvider)?.hasDraftChanges ==
          true;
      final changed =
          password.text.isNotEmpty ||
          selection?.context.customer?.id != original?.customer?.id ||
          selection?.context.covenantId != original?.covenantId ||
          draftChanged;
      if (changed) {
        final l = context.l10n;
        final leave = await showAlertDialog(
          context: context,
          title: l.allChangesWillBeLostCloseThisScreen,
          cancelActionText: l.cancel,
          defaultActionText: l.leaveWithoutSaving,
          isDestructiveAction: true,
        );
        if (!context.mounted || leave != true) return;
      }
      context.pop();
    }

    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) closePage();
      },
      child: Column(
        children: [
          _PaymentChangeSteps(
            current: step,
            onPrevious: saving || generating ? null : goBackTo,
          ),
          Expanded(
            child: switch (step) {
              _PaymentStep.customer => const PaymentChangeCustomerPage(),
              _PaymentStep.payments => PaymentFinancialPage(
                onReview: (value) => preview.value = value,
              ),
              _PaymentStep.review => PaymentReviewPage(
                preview: preview.value!,
                query: query,
                password: password,
              ),
            },
          ),
        ],
      ),
    );
  }
}
