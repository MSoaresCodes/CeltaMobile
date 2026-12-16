import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../payment_change_entity_factory.dart';

void main() {
  test('equal values in different units are distinct', () {
    final adjustment = PaymentChangeEntityFactory.makeAdjustment();
    expect(adjustment, PaymentChangeEntityFactory.makeAdjustment());
    expect(adjustment.value, 250);
    expect(
      adjustment,
      isNot(
        PaymentChangeEntityFactory.makeAdjustment(
          type: PaymentChangeAdjustmentType.percentage,
        ),
      ),
    );
  });
}
