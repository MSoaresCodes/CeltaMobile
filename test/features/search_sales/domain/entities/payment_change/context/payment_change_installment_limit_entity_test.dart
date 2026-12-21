import 'package:flutter_test/flutter_test.dart';

import '../payment_change_context_factory.dart';

void main() {
  test(
    'installment limits preserve the threshold in cents and compare maximums',
    () {
      final value = PaymentChangeContextFactory.makeInstallmentLimit();
      expect(value, PaymentChangeContextFactory.makeInstallmentLimit());
      expect(
        value,
        isNot(PaymentChangeContextFactory.makeInstallmentLimit(maximum: 4)),
      );
      expect(value.aboveCents, 2000);
    },
  );
}
