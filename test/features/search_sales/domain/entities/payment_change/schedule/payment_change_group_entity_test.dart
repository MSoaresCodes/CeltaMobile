import 'package:flutter_test/flutter_test.dart';

import '../payment_change_entity_factory.dart';

void main() {
  test('groups snapshot portions and distinguish a missing default method', () {
    final portions = [PaymentChangeEntityFactory.makePortion()];
    final group = PaymentChangeEntityFactory.makeGroup(portions: portions);
    portions.clear();

    expect(group.defaultMethodId, isNull);
    expect(group, PaymentChangeEntityFactory.makeGroup());
    expect(
      group,
      isNot(PaymentChangeEntityFactory.makeGroup(defaultMethodId: 8)),
    );
    expect(group.portions.clear, throwsUnsupportedError);
  });
}
