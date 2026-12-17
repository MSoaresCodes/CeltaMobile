import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_entity_factory.dart';
import '../../../../domain/entities/payment_change/payment_change_operation_factory.dart';

void main() {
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
}
