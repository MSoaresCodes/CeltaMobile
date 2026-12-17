import 'package:flutter_test/flutter_test.dart';

import '../payment_change_entity_factory.dart';

void main() {
  test('new portions and allocations default to zero IDs', () {
    final portion = PaymentChangeEntityFactory.makeNewPortion();
    expect(portion.id, 0);
    expect(portion.allocations.single.id, 0);
  });

  test('portions retain their business day and snapshot allocations', () {
    final allocations = [PaymentChangeEntityFactory.makeAllocation()];
    final portion = PaymentChangeEntityFactory.makePortion(
      allocations: allocations,
    );
    allocations.clear();

    expect(portion.id, 31);
    expect(portion.dueDate, DateTime.utc(2026, 11, 18));
    expect(portion, PaymentChangeEntityFactory.makePortion());
    expect(portion.allocations.clear, throwsUnsupportedError);
  });
}
