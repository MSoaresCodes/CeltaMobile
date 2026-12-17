import 'package:flutter_test/flutter_test.dart';

import '../payment_change_operation_factory.dart';

void main() {
  test('save input equality includes the revision and covenant choice', () {
    final input = PaymentChangeOperationFactory.makeSave();
    expect(input, PaymentChangeOperationFactory.makeSave());
    expect(
      input,
      isNot(PaymentChangeOperationFactory.makeSave(revision: 'r8')),
    );
    expect(
      input,
      isNot(PaymentChangeOperationFactory.makeSave(covenantId: null)),
    );
  });
}
