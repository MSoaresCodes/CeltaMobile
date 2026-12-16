import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../payment_change_operation_factory.dart';

void main() {
  test('typed failures distinguish rejection codes and block reasons', () {
    final blocked = PaymentChangeOperationFactory.makeFailure(
      code: PaymentChangeFailureCode.paymentChangeBlocked,
      reason: PaymentChangeBlockReason.saleCancelled,
    );

    expect(blocked, isNot(PaymentChangeOperationFactory.makeFailure()));
    expect(
      blocked,
      isNot(
        PaymentChangeOperationFactory.makeFailure(
          code: PaymentChangeFailureCode.paymentChangeBlocked,
          reason: PaymentChangeBlockReason.transferRequiresTitleChange,
        ),
      ),
    );
    expect(
      blocked,
      PaymentChangeOperationFactory.makeFailure(
        code: PaymentChangeFailureCode.paymentChangeBlocked,
        reason: PaymentChangeBlockReason.saleCancelled,
      ),
    );
  });
}
