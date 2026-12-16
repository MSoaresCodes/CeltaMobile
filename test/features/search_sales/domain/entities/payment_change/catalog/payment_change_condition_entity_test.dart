import 'package:flutter_test/flutter_test.dart';

import '../payment_change_context_factory.dart';

void main() {
  test('condition equality includes the internal read-sale flag', () {
    final value = PaymentChangeContextFactory.makeCondition();
    expect(value, PaymentChangeContextFactory.makeCondition());
    expect(
      value,
      isNot(PaymentChangeContextFactory.makeCondition(internalReadSale: false)),
    );
    expect(value.internalReadSale, isTrue);
  });
}
