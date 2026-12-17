import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_entity_factory.dart';
import 'schedule_json_fixtures.dart';

void main() {
  test('adjustment round-trips between its entity and Commerce JSON', () {
    final entity = PaymentChangeEntityFactory.makeAdjustment(
      type: PaymentChangeAdjustmentType.percentage,
    );
    final model = PaymentChangeAdjustmentModel.fromEntity(entity);
    expect(model.toJson(), adjustmentJson);
    final parsed = PaymentChangeAdjustmentModel.fromJson(adjustmentJson);
    expect(parsed.toEntity(), entity);
    expect(parsed.toJson(), adjustmentJson);
  });

  test('rejects malformed adjustment values', () {
    expect(
      () => PaymentChangeAdjustmentModel.fromJson(const {
        'value': 250,
        'type': 'percentage',
      }),
      throwsFormatException,
    );
    expect(
      () => PaymentChangeAdjustmentModel.fromJson(const {
        'type': 'basisPoints',
        'value': '250',
      }),
      throwsA(isA<TypeError>()),
    );
  });
}
