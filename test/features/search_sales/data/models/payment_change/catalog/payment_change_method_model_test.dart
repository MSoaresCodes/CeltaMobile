import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_context_factory.dart';
import '../context_json_fixtures.dart';

void main() {
  test('method round-trips between its entity and Commerce JSON', () {
    final entity = PaymentChangeContextFactory.makeMethod();
    expect(PaymentChangeMethodModel.fromEntity(entity).toJson(), methodJson);
    final model = PaymentChangeMethodModel.fromJson(methodJson);
    expect(model.toEntity(), entity);
    expect(model.toJson(), methodJson);
  });
}
