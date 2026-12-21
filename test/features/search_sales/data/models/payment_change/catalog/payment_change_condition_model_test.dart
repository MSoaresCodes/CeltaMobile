import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_context_factory.dart';
import '../context_json_fixtures.dart';

void main() {
  test('legacy zero-day preset uses the explicit ERP flag when available', () {
    final json = Map.of(conditionJson)
      ..['description'] = 'À vista'
      ..['composition'] = '0'
      ..['internalReadSale'] = false;
    expect(PaymentChangeConditionModel.fromJson(json).isAtSight, isTrue);
    json['isAtSight'] = false;
    expect(PaymentChangeConditionModel.fromJson(json).isAtSight, isFalse);
  });

  test('condition round-trips between its entity and Commerce JSON', () {
    final entity = PaymentChangeContextFactory.makeCondition();
    expect(
      PaymentChangeConditionModel.fromEntity(entity).toJson(),
      conditionJson,
    );
    final model = PaymentChangeConditionModel.fromJson(conditionJson);
    expect(model.toEntity(), entity);
    expect(model.toJson(), conditionJson);
  });
}
