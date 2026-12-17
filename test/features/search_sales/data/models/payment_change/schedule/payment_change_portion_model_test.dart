import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_entity_factory.dart';
import 'schedule_json_fixtures.dart';

void main() {
  test('portion round-trips between its entity and Commerce JSON', () {
    final entity = PaymentChangeEntityFactory.makePortion();
    final model = PaymentChangePortionModel.fromEntity(entity);
    expect(model.toJson(), portionJson);
    final parsed = PaymentChangePortionModel.fromJson(portionJson);
    expect(parsed.toEntity(), entity);
    expect(parsed.toJson(), portionJson);
  });

  test('rejects invalid dates and timestamps', () {
    for (final date in ['2026-02-30', '2026-11-18T00:00:00Z', '2026-1-18']) {
      expect(
        () => PaymentChangePortionModel.fromJson({
          ...portionJson,
          'dueDate': date,
        }),
        throwsFormatException,
      );
    }
  });
}
