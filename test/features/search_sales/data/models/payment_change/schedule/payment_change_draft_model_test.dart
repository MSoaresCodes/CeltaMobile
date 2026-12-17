import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_entity_factory.dart';
import 'schedule_json_fixtures.dart';

void main() {
  test('draft round-trips between its entity and Commerce JSON', () {
    final entity = PaymentChangeEntityFactory.makeDraft(
      groups: [
        PaymentChangeEntityFactory.makeGroup(
          representation: PaymentChangeRepresentation.nonFiscal,
        ),
      ],
    );
    final model = PaymentChangeDraftModel.fromEntity(entity);
    expect(model.toJson(), draftJson);
    final parsed = PaymentChangeDraftModel.fromJson(draftJson);
    expect(parsed.toEntity(), entity);
    expect(parsed.toJson(), draftJson);
  });

  test('accepts explicit null for an optional adjustment', () {
    final parsed = PaymentChangeDraftModel.fromJson(const {
      ...draftJson,
      'surcharge': null,
    });
    expect(parsed.surcharge, isNull);
    expect(parsed.toJson(), draftJson);
  });
}
