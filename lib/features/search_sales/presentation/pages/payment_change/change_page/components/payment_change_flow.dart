part of '../payment_change_page.dart';

class _PaymentChangeFlow extends HookConsumerWidget {
  const _PaymentChangeFlow({required this.query, required this.receipt});
  final PaymentReceiptInput? receipt;
  final SaleMovementQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dismissed = useState(false);
    final session = ref.watch(paymentChangeContextControllerProvider);
    final eligible = session.asData?.value.startConditionId != null;
    final input = receipt;
    final automation = input == null || dismissed.value || !eligible
        ? null
        : receiptSuggestionControllerProvider(input);
    final suggestion = automation == null ? null : ref.watch(automation);
    if (automation != null) {
      ref.listen(paymentChangeContextControllerProvider, (p, n) {
        if (p?.asData != null && !identical(p, n)) {
          dismissed.value = true;
        }
      });
    }
    final operations = <ProviderListenable<AsyncValue<dynamic>>>[
      paymentChangeEditorControllerProvider,
      paymentChangePreviewControllerProvider,
      paymentChangeSaveControllerProvider,
    ];
    ref.observeLoading(operations);
    final navigation = ref.watch(
      paymentChangeDraftControllerProvider.select(
        (s) => (
          step: eligible
              ? s?.step ?? PaymentDraftStep.customer
              : PaymentDraftStep.customer,
          position: s?.resumablePosition,
          review: s?.canResumeReview(session.asData?.value) ?? false,
        ),
      ),
    );
    final step = navigation.step;
    final schedule = useValueNotifier<PaymentScheduleAction?>(null, [step]);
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

    VoidCallback? action(PaymentDraftStep target, PaymentScheduleAction? form) {
      if (!eligible || target == step || suggestion?.isLoading == true) {
        return null;
      }
      final edits = ref.read(paymentChangeDraftControllerProvider.notifier);
      if (target.index < step.index) {
        return () {
          if (target == PaymentDraftStep.customer) dismissed.value = true;
          primaryFocus?.unfocus();
          edits.goBackTo(target);
          ref.invalidate(paymentChangePreviewControllerProvider);
        };
      }
      final position = navigation.position;
      switch (target) {
        case PaymentDraftStep.customer:
          return null;
        case PaymentDraftStep.installments:
          return edits.startPayments;
        case PaymentDraftStep.payments:
          if (step == PaymentDraftStep.installments) return form?.submit;
          return position == null ? null : () => edits.openGroup(position);
        case PaymentDraftStep.review:
          if (position == null ||
              !navigation.review ||
              (step == PaymentDraftStep.installments &&
                  form?.unchanged != true)) {
            return null;
          }
          return () async {
            primaryFocus?.unfocus();
            if (step != PaymentDraftStep.payments) edits.openGroup(position);
            await ref
                .read(paymentChangeEditorControllerProvider.notifier)
                .prepareReview();
          };
      }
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
          ValueListenableBuilder(
            valueListenable: schedule,
            builder: (_, form, _) => _PaymentChangeSteps(
              current: step,
              action: (target) => action(target, form),
            ),
          ),
          if (eligible &&
              automation != null &&
              suggestion != null &&
              (suggestion.hasError || suggestion.value != null))
            _PaymentReceiptPanel(
              input: input!,
              result: suggestion,
              retry: () => ref.invalidate(automation),
              session: session.requireValue,
              step: step,
            ),
          Expanded(
            child: switch (step) {
              PaymentDraftStep.customer => const PaymentChangeCustomerPage(),
              PaymentDraftStep.installments => PaymentInstallmentsPage(
                action: schedule,
              ),
              PaymentDraftStep.payments => const PaymentFinancialPage(),
              PaymentDraftStep.review => const PaymentReviewPage(),
            },
          ),
        ],
      ),
    );
  }
}
