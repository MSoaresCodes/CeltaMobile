import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_entity_factory.dart';
import '../../../../domain/entities/payment_change/payment_change_operation_factory.dart';

void main() {
  test('save round-trips every draft group without carrying the password', () {
    final entity = PaymentChangeOperationFactory.makeSave(
      draft: PaymentChangeEntityFactory.makeDraft(
        surcharge: PaymentChangeEntityFactory.makeAdjustment(
          value: 125,
          type: PaymentChangeAdjustmentType.percentage,
        ),
        groups: [
          for (final representation in PaymentChangeRepresentation.values)
            PaymentChangeEntityFactory.makeGroup(
              representation: representation,
              portions: [
                PaymentChangeEntityFactory.makePortion(
                  id: 0,
                  allocations: [
                    PaymentChangeEntityFactory.makeAllocation(id: 0),
                    PaymentChangeEntityFactory.makeAllocation(
                      id: 0,
                      methodId: 1,
                      amountCents: 2000,
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
    const group = {
      'baseDate': '2026-11-18',
      'dueCents': 4190,
      'conditionId': 5,
      'composition': '30',
      'portions': [
        {
          'id': 0,
          'dueDate': '2026-11-18',
          'amountCents': 4190,
          'changeCents': 0,
          'financialCreditCents': 0,
          'allocations': [
            {'id': 0, 'methodId': 8, 'amountCents': 2190},
            {'id': 0, 'methodId': 1, 'amountCents': 2000},
          ],
        },
      ],
    };
    final json = {
      'enterpriseId': 3,
      'movementId': 701,
      'customerId': 10,
      'covenantId': 9,
      'revision': 'r7',
      'draft': {
        'discount': const {'type': 'cents', 'value': 250},
        'surcharge': const {'type': 'basisPoints', 'value': 125},
        'groups': [
          {...group, 'representation': 'fiscal'},
          {...group, 'representation': 'nonFiscal'},
        ],
      },
    };

    final model = PaymentChangeSaveInputModel.fromJson({
      ...json,
      'customerPassword': 'test-only',
    });
    expect(model.toEntity(), entity);
    expect(model.toJson(), json);
    expect(PaymentChangeSaveInputModel.fromEntity(entity).toJson(), json);
  });

  test('saving without a covenant omits its ID', () {
    final entity = PaymentChangeOperationFactory.makeSave(covenantId: null);
    final json = PaymentChangeSaveInputModel.fromEntity(entity).toJson();
    expect(json.containsKey('covenantId'), isFalse);
    expect(PaymentChangeSaveInputModel.fromJson(json).toEntity(), entity);
  });
}
