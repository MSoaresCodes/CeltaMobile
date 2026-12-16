import 'package:flutter_test/flutter_test.dart';

import '../payment_change_operation_factory.dart';

void main() {
  test('original selection differs from clearing a selected covenant', () {
    final original = PaymentChangeOperationFactory.makeOriginalSelection();
    final withoutCovenant =
        PaymentChangeOperationFactory.makeCustomerSelection();
    final withCovenant = PaymentChangeOperationFactory.makeCustomerSelection(
      covenantId: 9,
    );

    expect(original.customerId, isNull);
    expect(withoutCovenant.customerId, 10);
    expect(withoutCovenant.covenantId, isNull);
    expect(withoutCovenant, isNot(original));
    expect(withoutCovenant, isNot(withCovenant));
    expect(
      withoutCovenant,
      PaymentChangeOperationFactory.makeCustomerSelection(),
    );
  });
}
