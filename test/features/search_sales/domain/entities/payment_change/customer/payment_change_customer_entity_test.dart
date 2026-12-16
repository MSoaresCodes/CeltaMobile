import 'package:flutter_test/flutter_test.dart';

import '../payment_change_context_factory.dart';

void main() {
  test('customer equality includes its ID', () {
    final value = PaymentChangeContextFactory.makeCustomer();
    expect(value, PaymentChangeContextFactory.makeCustomer());
    expect(value, isNot(PaymentChangeContextFactory.makeCustomer(id: 20)));
  });
}
