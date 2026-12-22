import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../domain/entities/payment_change/payment_change_context_factory.dart';

import '../../domain/entities/payment_change/payment_change_operation_factory.dart';

void main() {
  final original = PaymentChangeContextFactory.makeEligible();
  test('uses verified method lists from the refreshed representation', () {
    final fiscal = PaymentChangeContextFactory.makeReplacementMethods(
      atSightMethods: [],
      manualMethods: [
        PaymentChangeContextFactory.makeReplacementMethod(5, 'PIX'),
      ],
    );
    final nonFiscal = PaymentChangeContextFactory.makeReplacementMethods(
      representation: PaymentChangeRepresentation.nonFiscal,
      atSightMethods: [
        PaymentChangeContextFactory.makeReplacementMethod(19, 'Check'),
      ],
      manualMethods: [],
    );
    final context = PaymentChangeContextFactory.makeEligible(
      customerId: 11,
      replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
        groups: [fiscal, nonFiscal],
      ),
    );
    final state = PaymentChangeContextState.refreshed(original, context);

    expect(
      state.replacementMethodsFor(PaymentChangeRepresentation.fiscal),
      fiscal,
    );
    expect(
      state.replacementMethodsFor(PaymentChangeRepresentation.nonFiscal),
      nonFiscal,
    );
    expect(state.replacementUnavailableReason, isNull);
  });

  test(
    'exposes the Commerce unavailability reason without legacy fallback',
    () {
      final context = PaymentChangeContextFactory.makeEligible(
        conditions: [
          PaymentChangeContextFactory.makeCondition(
            isAtSight: true,
            internalReadSale: false,
          ),
        ],
        replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
          unavailableReason:
              PaymentChangeBlockReason.unavailableAtSightCondition,
        ),
      );
      final state = PaymentChangeContextState.initial(context);

      expect(
        state.replacementUnavailableReason,
        PaymentChangeBlockReason.unavailableAtSightCondition,
      );
    },
  );

  test(
    'reports the server reason when no replacement methods are eligible',
    () {
      final state = PaymentChangeContextState.initial(
        PaymentChangeContextFactory.makeEligible(
          replacementOptions:
              PaymentChangeContextFactory.makeReplacementOptions(
                unavailableReason:
                    PaymentChangeBlockReason.noEligibleReplacementMethods,
              ),
        ),
      );

      expect(
        state.replacementUnavailableReason,
        PaymentChangeBlockReason.noEligibleReplacementMethods,
      );
    },
  );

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
