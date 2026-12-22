import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_entity_factory.dart';
import '../../../../domain/entities/payment_change/payment_change_operation_factory.dart';

void main() {
  test('single-date replacement omits the interval and sends a date only', () {
    final schedule = PaymentChangeOperationFactory.makeReplacementSchedule();
    final input = PaymentChangeOperationFactory.makeGeneration(
      replacementSchedule: schedule,
    );
    final json = PaymentChangeGenerationInputModel.fromEntity(input).toJson();

    expect(json['replacementSchedule'], {
      'count': 1,
      'firstDueDate': '2026-12-16',
    });
    expect(json.containsKey('amountOnly'), isFalse);
    expect(PaymentChangeGenerationInputModel.fromJson(json).toEntity(), input);
  });

  test('multiple-date replacement preserves count and interval', () {
    final schedule = PaymentChangeOperationFactory.makeReplacementSchedule(
      count: 3,
      intervalDays: 30,
    );
    final input = PaymentChangeOperationFactory.makeGeneration(
      replacementSchedule: schedule,
    );
    final json = PaymentChangeGenerationInputModel.fromEntity(input).toJson();

    expect(json['replacementSchedule'], {
      'count': 3,
      'firstDueDate': '2026-12-16',
      'intervalDays': 30,
    });
    expect(PaymentChangeGenerationInputModel.fromJson(json).toEntity(), input);
    expect(input, isNot(PaymentChangeOperationFactory.makeGeneration()));
  });

  test(
    'generation round-trips a single representation and optional adjustments',
    () {
      final entity = PaymentChangeOperationFactory.makeGeneration(
        representation: PaymentChangeRepresentation.nonFiscal,
        discount: PaymentChangeEntityFactory.makeAdjustment(
          type: PaymentChangeAdjustmentType.percentage,
        ),
      );
      const json = {
        'enterpriseId': 3,
        'movementId': 701,
        'customerId': 10,
        'revision': 'r7',
        'representation': 'nonFiscal',
        'baseDate': '2026-11-18',
        'conditionId': 5,
        'discount': {'type': 'basisPoints', 'value': 250},
        'surcharge': null,
      };

      final model = PaymentChangeGenerationInputModel.fromJson(json);
      expect(model.toEntity(), entity);
      expect(model.toJson(), json);
      expect(
        PaymentChangeGenerationInputModel.fromEntity(entity).toJson(),
        json,
      );
    },
  );
  test('amount-only requests preserve the flag and the exact percentage', () {
    final input = PaymentChangeOperationFactory.makeGeneration(
      amountOnly: true,
      discount: PaymentChangeEntityFactory.makeAdjustment(
        value: 1000,
        type: PaymentChangeAdjustmentType.percentage,
      ),
    );
    final json = PaymentChangeGenerationInputModel.fromEntity(input).toJson();
    expect(json['amountOnly'], isTrue);
    expect(json.containsKey('replacementSchedule'), isFalse);
    expect(json['discount'], {'type': 'basisPoints', 'value': 1000});
    expect(PaymentChangeGenerationInputModel.fromJson(json).toEntity(), input);
  });
}
