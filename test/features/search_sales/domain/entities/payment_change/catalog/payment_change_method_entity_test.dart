import 'package:flutter_test/flutter_test.dart';

import '../payment_change_context_factory.dart';

void main() {
  test('methods with different actions are distinct', () {
    final value = PaymentChangeContextFactory.makeMethod();
    expect(value, PaymentChangeContextFactory.makeMethod());
    expect(
      value,
      isNot(PaymentChangeContextFactory.makeMethod(action: 'Check')),
    );
  });
}
