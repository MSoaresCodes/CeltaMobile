import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../payment_change_operation_factory.dart';

void main() {
  test('both committed outcomes represent a successful save', () {
    final updated = PaymentChangeOperationFactory.makeCommitted(
      includeSale: true,
    );
    final withoutDetails = PaymentChangeOperationFactory.makeCommitted();

    expect(updated.sale?.id, 701);
    expect(updated.sale?.enterpriseId, 3);
    expect(withoutDetails.sale, isNull);
    expect(updated, isNot(withoutDetails));
    expect(
      updated,
      PaymentChangeOperationFactory.makeCommitted(includeSale: true),
    );
  });

  test('rejection, conflict and unknown delivery are distinct outcomes', () {
    final rejected = PaymentChangeOperationFactory.makeRejected();
    final conflict = PaymentChangeOperationFactory.makeConflict();
    final unknown = PaymentChangeOperationFactory.makeUnknownDelivery();

    expect(rejected.failure.code, PaymentChangeFailureCode.invalidTotals);
    expect(conflict.failure.code, PaymentChangeFailureCode.staleRevision);
    expect({rejected, conflict, unknown}.length, 3);
    expect(unknown, isNot(PaymentChangeOperationFactory.makeCommitted()));
    expect(unknown, PaymentChangeOperationFactory.makeUnknownDelivery());
  });
}
