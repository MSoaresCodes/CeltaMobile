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
    if (documentType == ReceiptDocument.other) {
      return ReceiptResolution.unsupportedDocument;
    }
    if (documentType == ReceiptDocument.unknown ||
        transactionStatus == ReceiptStatus.unknown) {
      return ReceiptResolution.uncertainExtraction;
    }
    if (transactionStatus != ReceiptStatus.completed) {
      return ReceiptResolution.invalidStatus;
    }
    final date = DateTime.tryParse(paymentDate ?? '');
    if (date == null ||
        date.toIso8601String().split('T').first != paymentDate ||
        paymentType == ReceiptMethod.unknown ||
        (amountCents ?? 0) <= 0 ||
        currency == null ||
        currency!.isEmpty) {
      return ReceiptResolution.uncertainExtraction;
    }
    if (date.isAfter(DateTime(today.year, today.month, today.day))) {
      return ReceiptResolution.invalidStatus;
    }
    if (canCompareRecipient(enterpriseCnpj) &&
        _cnpj(enterpriseCnpj) != _cnpj(recipientCnpj)) {
      return ReceiptResolution.recipientMismatch;
    }
    if (currency != 'BRL') return ReceiptResolution.wrongCurrency;
    if (amountCents! > sale.netAmountInCents!) {
      return ReceiptResolution.excessiveAmount;
    }
    return null;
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
