enum PaymentChangeRepresentation {
  fiscal('fiscal'),
  nonFiscal('nonFiscal');

  const PaymentChangeRepresentation(this.wireValue);

  final String wireValue;

  static PaymentChangeRepresentation fromWireValue(Object? value) {
    for (final representation in values) {
      if (representation.wireValue == value) return representation;
    }
    throw const FormatException('Invalid payment representation');
  }
}
