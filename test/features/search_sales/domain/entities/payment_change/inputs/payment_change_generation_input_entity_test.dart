import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../payment_change_entity_factory.dart';
import '../payment_change_operation_factory.dart';

void main() {
  test('generation retains its business date and compares its inputs', () {
    final input = PaymentChangeOperationFactory.makeGeneration();

    expect(input.baseDate, DateTime.utc(2026, 11, 18));
    expect(input.discount, isNull);
    expect(input, PaymentChangeOperationFactory.makeGeneration());
    expect(
      input,
      isNot(PaymentChangeOperationFactory.makeGeneration(revision: 'r8')),
    );
    expect(
      input,
      isNot(
        PaymentChangeOperationFactory.makeGeneration(
          representation: PaymentChangeRepresentation.nonFiscal,
        ),
      ),
    );
    expect(
      input,
      isNot(
        PaymentChangeOperationFactory.makeGeneration(
          discount: PaymentChangeEntityFactory.makeAdjustment(),
        ),
      ),
    );
  });
}
