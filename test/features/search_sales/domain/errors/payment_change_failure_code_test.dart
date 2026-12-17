import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'decodes payment error names and falls back for missing or unknown codes',
    () {
      for (final code in PaymentChangeFailureCode.values) {
        expect(PaymentChangeFailureCode.fromWireValue(code.wireValue), code);
      }
      for (final value in [null, 42, 'NewCode']) {
        expect(
          PaymentChangeFailureCode.fromWireValue(value),
          PaymentChangeFailureCode.unknown,
        );
      }
    },
  );
}
