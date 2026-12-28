part of '../payment_change_page.dart';

class _PaymentChangeFlow extends ConsumerWidget {
  const _PaymentChangeFlow({required this.query, required this.receipt});
  final PaymentReceiptInput? receipt;
  final SaleMovementQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final operations = <ProviderListenable<AsyncValue<dynamic>>>[
      paymentChangeEditorControllerProvider,
      paymentChangePreviewControllerProvider,
      paymentChangeSaveControllerProvider,
    ];
    ref.observeLoading(operations);
    final session = ref.watch(paymentChangeContextControllerProvider);
    final eligible = session.asData?.value.startConditionId != null;
    final step = ref.watch(
      paymentChangeDraftControllerProvider.select(
        (s) => eligible
            ? s?.step ?? PaymentDraftStep.customer
            : PaymentDraftStep.customer,
      ),
    );
    ref.listen(paymentChangeSaveControllerProvider, (previous, next) {
      if (next.asData?.value != null) {
        next.showToastOnSuccess(
          context,
          previous: previous,
          message: context.l10n.paymentSaved,
        );
        next.doOnSuccess(previous, context.pop);
        return;
      }
      if (next.isLoading) return;
      final error = next.error;
      if (error == PaymentChangeFailureCode.movementNotFound) {
        ref.invalidate(saleMovementDetailsProvider(query));
      }
      if (error
          case PaymentChangeBlockReason() ||
              PaymentChangeFailureCode(reloadsAfterSaveFailure: true)) {
        ref
            .read(paymentChangeDraftControllerProvider.notifier)
            .goBackTo(.payments);
        ref.invalidate(paymentChangePreviewControllerProvider);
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

    void goBackTo(PaymentDraftStep target) {
      if (target.index >= step.index) return;
      primaryFocus?.unfocus();
      ref.read(paymentChangeDraftControllerProvider.notifier).goBackTo(target);
      ref.invalidate(paymentChangePreviewControllerProvider);
    }

    Future<void> closePage() async {
      if (operations.any((provider) => ref.read(provider).isLoading)) return;
      final selection = ref.read(paymentChangeContextControllerProvider).value;
      final original = selection?.original;
      final draft = ref.read(paymentChangeDraftControllerProvider);
      final changed =
          draft?.hasDraftChanges == true ||
          draft?.password.isNotEmpty == true ||
          selection?.context.customer?.id != original?.customer?.id ||
          selection?.context.covenantId != original?.covenantId;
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
          _PaymentChangeSteps(current: step, onPrevious: goBackTo),
          if (eligible && receipt != null)
            _PaymentReceiptPanel(
              input: receipt!,
              session: session.requireValue,
              step: step,
            ),
          Expanded(
            child: switch (step) {
              PaymentDraftStep.customer => const PaymentChangeCustomerPage(),
              PaymentDraftStep.installments => const PaymentInstallmentsPage(),
              PaymentDraftStep.payments => const PaymentFinancialPage(),
              PaymentDraftStep.review => const PaymentReviewPage(),
            },
          ),
        ],
      ),
    );
  }
}
