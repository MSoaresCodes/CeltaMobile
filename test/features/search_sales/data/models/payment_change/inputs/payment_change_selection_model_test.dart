import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_operation_factory.dart';

void main() {
  test(
    'initial selection omits both IDs and customer-only clears the covenant',
    () {
      final original = PaymentChangeOperationFactory.makeOriginalSelection();
      final customer = PaymentChangeOperationFactory.makeCustomerSelection();
      final linked = PaymentChangeOperationFactory.makeCustomerSelection(
        covenantId: 9,
      );
      const originalJson = {'enterpriseId': 3, 'movementId': 701};
      const customerJson = {...originalJson, 'customerId': 10};
      const linkedJson = {...customerJson, 'covenantId': 9};

      expect(
        PaymentChangeSelectionModel.fromEntity(original).toJson(),
        originalJson,
      );
      expect(
        PaymentChangeSelectionModel.fromEntity(customer).toJson(),
        customerJson,
      );
      expect(
        PaymentChangeSelectionModel.fromEntity(linked).toJson(),
        linkedJson,
      );
      expect(
        PaymentChangeSelectionModel.fromJson(originalJson).toEntity(),
        original,
      );
      expect(
        PaymentChangeSelectionModel.fromJson(customerJson).toEntity(),
        customer,
      );
      expect(
        PaymentChangeSelectionModel.fromJson(linkedJson).toEntity(),
        linked,
      );
    },
  );

  test('selection rejects a covenant without a customer', () {
    expect(
      () => PaymentChangeSelectionModel.fromJson(const {
        'enterpriseId': 3,
        'movementId': 701,
        'covenantId': 9,
      }),
      throwsFormatException,
    );
  });
}
