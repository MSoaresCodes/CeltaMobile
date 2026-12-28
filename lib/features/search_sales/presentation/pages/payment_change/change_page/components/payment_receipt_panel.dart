part of '../payment_change_page.dart';

class _PaymentReceiptPanel extends HookConsumerWidget {
  const _PaymentReceiptPanel({
    required this.input,
    required this.session,
    required this.step,
  });
  final PaymentReceiptInput input;
  final PaymentChangeContextState session;
  final PaymentDraftStep step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final original = useMemoized(() => session.original, [input]);
    final hidden = useState(false);
    final suggestion = useState<ReceiptSuggestion?>(null);
    if (hidden.value || !identical(original, session.context)) {
      return const SizedBox.shrink();
    }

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
    final reason = rejection ?? suggestion.value?.resolution;
    final warning = switch (reason) {
      ReceiptResolution.invalidStatus => l.receiptInvalidStatus,
      ReceiptResolution.recipientMismatch => l.receiptWrongRecipient,
      ReceiptResolution.excessiveAmount => l.receiptExcess,
      ReceiptResolution.wrongCurrency => l.receiptWrongCurrency,
      ReceiptResolution.restricted =>
        suggestion.value?.restrictionDescription ?? l.receiptChooseMethod,
      ReceiptResolution.noMatch ||
      ReceiptResolution.selectMethod ||
      ReceiptResolution.manualAllocation ||
      ReceiptResolution.manualSchedule => l.receiptChooseMethod,
      null ||
      ReceiptResolution.partial ||
      ReceiptResolution.readyForPreview => null,
      ReceiptResolution.unavailable => l.salePaymentsReadOnly,
      ReceiptResolution.staleContext => l.paymentSaleChanged,
      ReceiptResolution.unsupportedDocument ||
      ReceiptResolution.uncertainExtraction => l.receiptUnclear,
    };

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
        if (warning != null) PaymentErrorText(warning),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            PrimaryTextButton(
              text: l.receiptPreview,
              isSmall: true,
              onPressed: preview,
            ),
            if (rejection == null &&
                step == PaymentDraftStep.payments &&
                suggestion.value == null)
              PrimaryTextButton(
                text: l.receiptSuggestedPayment,
                isSmall: true,
                onPressed: () {
                  suggestion.value = ref
                      .read(paymentChangeDraftControllerProvider.notifier)
                      .applyReceipt(reading, original: original);
                },
              ),
            PrimaryTextButton(
              text: suggestion.value?.remainingCents != null
                  ? l.receiptEditSuggestion
                  : l.receiptManual,
              isSmall: true,
              onPressed: () => hidden.value = true,
            ),
          ],
        ),
      ],
    );
  }
}
