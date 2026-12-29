part of '../payment_change_page.dart';

class _PaymentReceiptPanel extends HookConsumerWidget {
  const _PaymentReceiptPanel({
    required this.input,
    required this.session,
    required this.step,
    required this.result,
    required this.retry,
    required this.edit,
  });
  final PaymentReceiptInput input;
  final PaymentChangeContextState session;
  final PaymentDraftStep step;
  final AsyncValue<ReceiptSuggestion?> result;
  final VoidCallback retry;
  final VoidCallback edit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final original = session.original;
    final manual = useState<ReceiptSuggestion?>(null);
    final suggestion = manual.value ?? result.asData?.value;
    final cnpj = ref.watch(
      enterprisesStateControllerProvider().select(
        (state) => state.asData?.value
            .where((enterprise) => enterprise.Code == original.enterpriseId)
            .singleOrNull
            ?.CnpjNumber,
      ),
    );
    final reading = input.reading;
    final rejection = reading.rejectionFor(
      original,
      DateTime.now(),
      enterpriseCnpj: cnpj,
    );
    final reason = rejection ?? suggestion?.resolution;
    final warning = switch (reason) {
      ReceiptResolution.invalidStatus => l.receiptInvalidStatus,
      ReceiptResolution.recipientMismatch => l.receiptWrongRecipient,
      ReceiptResolution.excessiveAmount => l.receiptExcess,
      ReceiptResolution.wrongCurrency => l.receiptWrongCurrency,
      ReceiptResolution.restricted =>
        suggestion?.restrictionDescription ?? l.receiptChooseMethod,
      ReceiptResolution.noMatch ||
      ReceiptResolution.manualAllocation => l.receiptChooseMethod,
      ReceiptResolution.selectMethod => null,
      ReceiptResolution.manualSchedule =>
        step == PaymentDraftStep.installments
            ? l.paymentGenerateInstallments
            : null,
      null ||
      ReceiptResolution.partial ||
      ReceiptResolution.readyForPreview => null,
      ReceiptResolution.unavailable => l.salePaymentsReadOnly,
      ReceiptResolution.staleContext => l.paymentSaleChanged,
      ReceiptResolution.unsupportedDocument ||
      ReceiptResolution.uncertainExtraction => l.receiptUnclear,
    };

    final target = suggestion?.target;
    final choosing =
        reason == ReceiptResolution.selectMethod &&
        step == PaymentDraftStep.payments &&
        target != null &&
        ref.watch(
          paymentChangeDraftControllerProvider.select(
            (s) => identical(s?.activeGroup?.portions.singleOrNull, target),
          ),
        );
    String selectionMessage(ReceiptSuggestion suggestion) {
      final method = suggestion.preselection?.methodDescription;
      if (method != null && manual.value == null) {
        return l.receiptPreselectedMethod(method);
      }
      final names = suggestion.candidates.map((m) => m.description).toSet();
      return names.length == 1
          ? l.receiptPossibleMethod(names.single)
          : l.receiptPossibleMethods(names.join(', '));
    }

    void preview() {
      showModalPage<void>(
        Column(
          children: [
            Expanded(child: ReceiptImagePreview(input.imagePath)),
            Padding(
              padding: const EdgeInsets.all(Sizes.p12),
              child: Column(
                children: [
                  PaymentMoney(l.receiptAmount, reading.amountCents),
                  if (reading.cardBrand case final brand?)
                    BaseText(brand.label),
                  if (!reading.canCompareRecipient(cnpj))
                    Text(l.receiptUnverified),
                  Text(l.receiptDuplicateWarning),
                  PrimaryTextButton(
                    text: l.close,
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
        context,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (result.hasError)
          PaymentErrorText(l.paymentFeedback(result.error!))
        else if (warning != null)
          PaymentErrorText(warning),
        if (choosing)
          BaseText(selectionMessage(suggestion!), textAlign: TextAlign.center),
        if (step == PaymentDraftStep.review) ...[
          if (reading.hasPayerDetails) BaseText(l.receiptCheckPayer),
          if (!reading.canCompareRecipient(cnpj)) BaseText(l.receiptUnverified),
          BaseText(l.receiptDuplicateWarning),
        ],
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            PrimaryTextButton(
              text: l.receiptPreview,
              isSmall: true,
              onPressed: preview,
            ),
            if (result.hasError && step == PaymentDraftStep.customer)
              PrimaryTextButton(
                text: l.tryAgain,
                isSmall: true,
                onPressed: retry,
              ),
            if (reason == ReceiptResolution.manualSchedule &&
                step == PaymentDraftStep.payments)
              PrimaryTextButton(
                text: l.receiptSuggestedPayment,
                isSmall: true,
                onPressed: () {
                  manual.value = ref
                      .read(paymentChangeDraftControllerProvider.notifier)
                      .applyReceipt(reading, original: original);
                },
              ),
            if (step == PaymentDraftStep.review)
              PrimaryTextButton(
                text: l.receiptEditSuggestion,
                isSmall: true,
                onPressed: edit,
              ),
          ],
        ),
      ],
    );
  }
}
