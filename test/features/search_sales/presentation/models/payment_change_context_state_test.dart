import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../domain/entities/payment_change/payment_change_context_factory.dart';

import '../../domain/entities/payment_change/payment_change_operation_factory.dart';

void main() {
  final original = PaymentChangeContextFactory.makeEligible();
  test('initial derives the customer and link from the original sale', () {
    final state = PaymentChangeContextState.initial(original);
    expect(state.original, same(original));
    expect(state.context, same(original));
    expect(
      state.selection,
      PaymentChangeOperationFactory.makeCustomerSelection(covenantId: 9),
    );
  });

  test('blocked context has only the original identity', () {
    final state = PaymentChangeContextState.initial(
      PaymentChangeContextFactory.makeBlocked(),
    );
    expect(
      state.selection,
      PaymentChangeOperationFactory.makeOriginalSelection(),
    );
  });

  test('refreshed keeps the snapshot and derives the new selection', () {
    final context = PaymentChangeContextFactory.makeEligible(
      customerId: 11,
      covenantId: null,
    );
    final state = PaymentChangeContextState.refreshed(original, context);
    expect(state.original, same(original));
    expect(
      state.selection,
      PaymentChangeOperationFactory.makeCustomerSelection(customerId: 11),
    );
    expect(state, isNot(PaymentChangeContextState.initial(original)));
  });
}
