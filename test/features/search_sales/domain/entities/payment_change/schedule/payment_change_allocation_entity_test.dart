import 'package:flutter_test/flutter_test.dart';

import '../payment_change_entity_factory.dart';

void main() {
  test('persisted and new allocations have distinct identities', () {
    final allocation = PaymentChangeEntityFactory.makeAllocation();
    expect(allocation.id, 41);
    expect(allocation, PaymentChangeEntityFactory.makeAllocation());
    expect(allocation, isNot(PaymentChangeEntityFactory.makeAllocation(id: 0)));
  });
}
