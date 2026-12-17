import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_operation_factory.dart';
import '../schedule/schedule_json_fixtures.dart';

void main() {
  test('save round-trips every draft group without carrying the password', () {
    final entity = PaymentChangeOperationFactory.makeSave();
    final json = {
      'enterpriseId': 3,
      'movementId': 701,
      'customerId': 10,
      'covenantId': 9,
      'revision': 'r7',
      'draft': {
        'discount': const {'type': 'cents', 'value': 250},
        'groups': [
          {...groupJson, 'representation': 'fiscal'},
          groupJson,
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
