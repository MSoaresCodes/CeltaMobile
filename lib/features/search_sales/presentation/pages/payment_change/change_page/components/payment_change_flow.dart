part of '../payment_change_page.dart';

class _PaymentChangeFlow extends ConsumerWidget {
  const _PaymentChangeFlow({required this.query});
  final SaleMovementQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final operations = <ProviderListenable<AsyncValue<dynamic>>>[
      paymentChangeEditorControllerProvider,
      paymentChangePreviewControllerProvider,
      paymentChangeSaveControllerProvider,
    ];
    ref.observeLoading(operations);
    final preview = ref.watch(paymentChangePreviewControllerProvider);
    ref.listen(paymentChangePreviewControllerProvider, (_, next) {
      if (next.asData?.value != null) {
        ref
            .read(paymentChangeDraftControllerProvider.notifier)
            .updateReviewInput(query: query);
      }
    });

    final session = ref.watch(paymentChangeContextControllerProvider);
    final index = ref.watch(
      paymentChangeDraftControllerProvider.select((s) => s?.activeGroupIndex),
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
        ref.read(paymentChangePreviewControllerProvider.notifier).clear();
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
        : preview.asData?.value != null
        ? _PaymentStep.review
        : _PaymentStep.payments;

    void goBackTo(_PaymentStep target) {
      if (target.index >= step.index) return;
      ref.read(paymentChangePreviewControllerProvider.notifier).clear();
      if (target == _PaymentStep.customer) {
        ref.read(paymentChangeDraftControllerProvider.notifier).openGroup(null);
      }
    }

    Future<void> closePage() async {
      if (operations.any((provider) => ref.read(provider).isLoading)) return;
      final selection = ref.read(paymentChangeContextControllerProvider).value;
      final original = selection?.original;
      final draftChanged =
          ref.read(paymentChangeDraftControllerProvider)?.hasDraftChanges ==
          true;
      final changed =
          (ref
                  .read(paymentChangeDraftControllerProvider)
                  ?.password
                  .isNotEmpty ??
              false) ||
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
          _PaymentChangeSteps(current: step, onPrevious: goBackTo),
          Expanded(
            child: switch (step) {
              _PaymentStep.customer => const PaymentChangeCustomerPage(),
              _PaymentStep.payments => const PaymentFinancialPage(),
              _PaymentStep.review => const PaymentReviewPage(),
            },
          ),
        ],
      ),
    );
  }
}
