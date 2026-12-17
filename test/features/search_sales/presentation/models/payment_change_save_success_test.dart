import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../domain/entities/payment_change/payment_change_operation_factory.dart';

void main() {
  test('a committed save can have updated details or no details', () {
    final sale = PaymentChangeOperationFactory.makeUpdatedSale();
    final updated = PaymentChangeSaveSuccess(sale);
    const withoutDetails = PaymentChangeSaveSuccess(null);
    expect(updated.sale, same(sale));
    expect(withoutDetails.sale, isNull);
    expect(updated, isNot(withoutDetails));
    expect(updated, PaymentChangeSaveSuccess(sale));
  });
}
