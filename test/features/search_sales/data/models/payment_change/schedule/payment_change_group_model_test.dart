import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_entity_factory.dart';
import 'schedule_json_fixtures.dart';

void main() {
  test('two fully assigned 47.50 payments omit the unused default on save', () {
    final group = PaymentChangeEntityFactory.makeGroup(
      dueCents: 9500,
      defaultMethodId: 8,
      portions: [
        for (final id in [31, 32])
          PaymentChangeEntityFactory.makePortion(
            id: id,
            amountCents: 4750,
            allocations: [
              PaymentChangeEntityFactory.makeAllocation(
                id: id,
                methodId: id,
                amountCents: 4750,
              ),
            ],
          ),
      ],
    );
    final json = PaymentChangeGroupModel.fromEntity(group).toJson();
    expect(json.containsKey('defaultMethodId'), isFalse);
    expect(
      PaymentChangeGroupModel.fromJson(json).toEntity().portions,
      group.portions,
    );
  });

  test('group round-trips between its entity and Commerce JSON', () {
    final entity = PaymentChangeEntityFactory.makeGroup(
      representation: PaymentChangeRepresentation.nonFiscal,
    );
    final model = PaymentChangeGroupModel.fromEntity(entity);
    expect(model.toJson(), groupJson);
    final parsed = PaymentChangeGroupModel.fromJson(groupJson);
    expect(parsed.toEntity(), entity);
    expect(parsed.toJson(), groupJson);
  });

  test('decodes fiscal groups and rejects unknown representations', () {
    final fiscal = PaymentChangeGroupModel.fromJson(const {
      'baseDate': '2026-11-18',
      'dueCents': 4190,
      'conditionId': 5,
      'composition': '30',
      'portions': [portionJson],
      'representation': 'fiscal',
      'defaultMethodId': 8,
    });
    expect(fiscal.representation, PaymentChangeRepresentation.fiscal);
    expect(fiscal.toJson()['defaultMethodId'], 8);
    expect(
      () => PaymentChangeGroupModel.fromJson(const {
        'baseDate': '2026-11-18',
        'dueCents': 4190,
        'conditionId': 5,
        'composition': '30',
        'portions': [portionJson],
        'representation': 'notFiscal',
      }),
      throwsFormatException,
    );
  });
}
