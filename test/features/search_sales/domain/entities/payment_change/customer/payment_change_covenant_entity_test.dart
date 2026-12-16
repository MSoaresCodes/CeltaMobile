import 'package:flutter_test/flutter_test.dart';

import '../payment_change_context_factory.dart';

void main() {
  test('covenants copy and protect installment limits', () {
    final limits = [PaymentChangeContextFactory.makeInstallmentLimit()];
    final covenant = PaymentChangeContextFactory.makeCovenant(limits: limits);
    limits.clear();

    expect(covenant, PaymentChangeContextFactory.makeCovenant());
    expect(covenant.installmentLimits.clear, throwsUnsupportedError);
  });
}
