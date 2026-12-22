import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_entity_factory.dart';
import 'schedule_json_fixtures.dart';

void main() {
  test('allocation round-trips between its entity and Commerce JSON', () {
    final entity = PaymentChangeEntityFactory.makeAllocation();
    final model = PaymentChangeAllocationModel.fromEntity(entity);
    expect(model.toJson(), allocationJson);
    final parsed = PaymentChangeAllocationModel.fromJson(allocationJson);
    expect(parsed.toEntity(), entity);
    expect(parsed.toJson(), allocationJson);
  });

  test('rejects fractional cent amounts', () {
    expect(
      () => PaymentChangeAllocationModel.fromJson(const {
        'id': 41,
        'methodId': 8,
        'amountCents': 2190.5,
      }),
      throwsA(isA<TypeError>()),
    );
  });

  test('preserves the saved ERP finalizer description from Commerce', () {
    final json = {
      ...allocationJson,
      'methodId': 4,
      'methodDescription': 'CONVENIO',
    };
    final allocation = PaymentChangeAllocationModel.fromJson(json).toEntity();

    expect(allocation.methodDescription, 'CONVENIO');
    expect(PaymentChangeAllocationModel.fromEntity(allocation).toJson(), json);
  });
}
