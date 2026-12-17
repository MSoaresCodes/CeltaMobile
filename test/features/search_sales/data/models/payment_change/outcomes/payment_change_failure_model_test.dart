import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_operation_factory.dart';

void main() {
  test(
    'structured Commerce errors round-trip their code and optional reason',
    () {
      final entity = PaymentChangeOperationFactory.makeFailure(
        code: PaymentChangeFailureCode.paymentChangeBlocked,
        reason: PaymentChangeBlockReason.saleCancelled,
      );
      const json = {'code': 'PaymentChangeBlocked', 'reason': 'SaleCancelled'};
      expect(PaymentChangeFailureModel.fromEntity(entity).toJson(), json);
      expect(PaymentChangeFailureModel.fromJson(json).toEntity(), entity);
      expect(
        PaymentChangeFailureModel.fromJson(const {
          'code': 'InvalidTotals',
        }).toJson(),
        {'code': 'InvalidTotals'},
      );
    },
  );

  test('unknown and missing error fields have distinct fallbacks', () {
    final unknown = PaymentChangeFailureModel.fromJson(const {
      'code': 'FutureCode',
      'reason': 'FutureReason',
    });
    final missing = PaymentChangeFailureModel.fromJson(const {});

    expect(unknown.code, PaymentChangeFailureCode.unknown);
    expect(unknown.reason, PaymentChangeBlockReason.unknown);
    expect(missing.code, PaymentChangeFailureCode.unknown);
    expect(missing.reason, isNull);
  });
}
