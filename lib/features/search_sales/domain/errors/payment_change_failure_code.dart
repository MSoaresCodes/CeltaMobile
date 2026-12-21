class PaymentValidationFailure implements Exception {
  final PaymentChangeFailureCode code;
  final String reason;
  const PaymentValidationFailure(this.code, this.reason);
}

enum PaymentChangeFailureCode implements Exception {
  invalidRequest('InvalidRequest'),
  staleRevision('StaleRevision'),
  paymentChangeBlocked('PaymentChangeBlocked'),
  accessDenied('AccessDenied'),
  movementNotFound('MovementNotFound'),
  paymentContextUnavailable('PaymentContextUnavailable'),
  invalidPaymentGroups('InvalidPaymentGroups'),
  invalidPayment('InvalidPayment'),
  invalidCovenant('InvalidCovenant'),
  covenantSaleBlocked('CovenantSaleBlocked'),
  installmentLimit('InstallmentLimit'),
  passwordRequired('PasswordRequired'),
  invalidPassword('InvalidPassword'),
  passwordVerificationUnavailable('PasswordVerificationUnavailable'),
  covenantCreditUnavailable('CovenantCreditUnavailable'),
  insufficientCredit('InsufficientCredit'),
  invalidMethod('InvalidMethod'),
  invalidCondition('InvalidCondition'),
  invalidInstallment('InvalidInstallment'),
  invalidAllocation('InvalidAllocation'),
  invalidAdjustment('InvalidAdjustment'),
  invalidTotals('InvalidTotals'),
  paymentChangeUnavailable('PaymentChangeUnavailable'),
  unsupportedPrecision('UnsupportedPrecision'),
  deliveryUnknown('DeliveryUnknown'),
  invalidResponse('InvalidResponse'),
  unknown('Unknown');

  const PaymentChangeFailureCode(this.wireValue);

  final String wireValue;

  bool get stopsEditing => this == accessDenied || this == movementNotFound;

  bool get requiresSaveRecheck =>
      this == deliveryUnknown ||
      this == paymentChangeUnavailable ||
      this == passwordVerificationUnavailable;

  bool get reloadsAfterSaveFailure =>
      this == staleRevision ||
      this == paymentChangeBlocked ||
      requiresSaveRecheck;

  static PaymentChangeFailureCode fromWireValue(Object? value) {
    for (final code in values) {
      if (code.wireValue == value) return code;
    }
    return unknown;
  }
}
