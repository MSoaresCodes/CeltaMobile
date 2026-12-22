enum PaymentChangeBlockReason implements Exception {
  saleCancelled('SaleCancelled'),
  transferRequiresTitleChange('TransferRequiresTitleChange'),
  missingFinancialRecords('MissingFinancialRecords'),
  unsupportedCustomer('UnsupportedCustomer'),
  inactiveCustomer('InactiveCustomer'),
  invalidCustomer('InvalidCustomer'),
  invalidCovenant('InvalidCovenant'),
  missingReadSaleCondition('MissingReadSaleCondition'),
  unavailableAtSightCondition('UnavailableAtSightCondition'),
  noEligibleReplacementMethods('NoEligibleReplacementMethods'),
  unsupportedSchedule('UnsupportedSchedule'),
  requiresErpValidation('RequiresErpValidation'),
  unknown('Unknown');

  const PaymentChangeBlockReason(this.wireValue);

  final String wireValue;

  static PaymentChangeBlockReason fromWireValue(String value) {
    for (final reason in values) {
      if (reason.wireValue == value) return reason;
    }
    return unknown;
  }
}
