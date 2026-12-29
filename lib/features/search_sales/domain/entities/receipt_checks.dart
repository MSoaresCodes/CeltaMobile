import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

extension ReceiptChecks on ReceiptReadingEntity {
  String? _cnpj(String? value) {
    final digits = value?.replaceAll(RegExp(r'[./\s-]'), '');
    return digits != null && RegExp(r'^\d{14}$').hasMatch(digits)
        ? digits
        : null;
  }

  bool canCompareRecipient(String? enterpriseCnpj) =>
      _cnpj(enterpriseCnpj) != null && _cnpj(recipientCnpj) != null;

  ReceiptResolution? rejectionFor(
    PaymentChangeContextEntity sale,
    DateTime today, {
    String? enterpriseCnpj,
  }) {
    if (!sale.eligible || sale.netAmountInCents == null) {
      return ReceiptResolution.unavailable;
    }
    return issuesFor(
      today: today,
      enterpriseCnpj: enterpriseCnpj,
      netCents: sale.netAmountInCents,
    ).map((issue) => issue.rejection).nonNulls.firstOrNull;
  }

  List<ReceiptIssue> issuesFor({
    required DateTime today,
    required int? netCents,
    DateTime? saleDate,
    String? enterpriseCnpj,
  }) {
    final expected = _cnpj(enterpriseCnpj);
    final recipient = _cnpj(recipientCnpj);
    final verified = expected != null && recipient != null;
    final date = DateTime.tryParse(paymentDate ?? '');
    final statusIssue = switch (transactionStatus) {
      ReceiptStatus.completed => null,
      ReceiptStatus.unknown => ReceiptIssue.unknownStatus,
      ReceiptStatus.scheduled => ReceiptIssue.scheduled,
      ReceiptStatus.pending => ReceiptIssue.pending,
      ReceiptStatus.cancelled => ReceiptIssue.cancelled,
      ReceiptStatus.reversed => ReceiptIssue.reversed,
    };
    return [
      if (verified && expected != recipient) ReceiptIssue.recipientMismatch,
      if (documentType == ReceiptDocument.other)
        ReceiptIssue.unsupportedDocument,
      if (documentType == ReceiptDocument.unknown) ReceiptIssue.unknownDocument,
      if (paymentType == ReceiptMethod.unknown) ReceiptIssue.unknownMethod,
      ?statusIssue,
      if (date == null ||
          date.toIso8601String().split('T').first != paymentDate)
        ReceiptIssue.missingDate
      else ...[
        if (date.isAfter(DateTime(today.year, today.month, today.day)))
          ReceiptIssue.futureDate,
        if (saleDate != null &&
            date != DateTime(saleDate.year, saleDate.month, saleDate.day))
          ReceiptIssue.differentDate,
      ],
      if ((amountCents ?? 0) <= 0 || currency == null || currency!.isEmpty)
        ReceiptIssue.missingAmount
      else if (currency != 'BRL')
        ReceiptIssue.wrongCurrency
      else if (netCents != null && amountCents! > netCents)
        ReceiptIssue.excessiveAmount
      else if (netCents != null && amountCents! < netCents)
        ReceiptIssue.partialPayment,
      if (!verified) ReceiptIssue.recipientUnverified,
    ];
  }

  Set<int> matchingMethodIds(PaymentChangeContextEntity sale) => {
    for (final method in sale.installmentPaymentMethods)
      if (method.id > 0 && _matches(method)) method.id,
  };

  bool _matches(PaymentChangeMethodEntity method) => switch (paymentType) {
    ReceiptMethod.pix => method.action == 'Pix',
    ReceiptMethod.debitCard =>
      method.action == 'DebitCard' ||
          (method.action == 'CreditCard' && method.formType == 'DebitCard'),
    ReceiptMethod.creditCard =>
      method.action == 'CreditCard' && method.formType != 'DebitCard',
    ReceiptMethod.bankTransfer || ReceiptMethod.unknown => false,
  };
}
