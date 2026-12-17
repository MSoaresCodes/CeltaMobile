import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../domain/entities/payment_change/payment_change_context_factory.dart';
import '../../domain/entities/payment_change/payment_change_entity_factory.dart';
import '../../domain/entities/payment_change/payment_change_operation_factory.dart';

void main() {
  final fiscal = PaymentChangeEntityFactory.makeGroup();
  final nonFiscal = PaymentChangeEntityFactory.makeGroup(
    representation: PaymentChangeRepresentation.nonFiscal,
  );
  final original = PaymentChangeContextFactory.makeEligible(
    groups: [fiscal, nonFiscal],
  );
  final initial = PaymentChangeState.initial(original);
  test('refresh status changes independently of the draft and submission', () {
    final pending = initial.copyWith(isRefreshingContext: true);
    expect(pending, isNot(initial));
    expect(pending.isSubmitting, isFalse);
    expect(pending.draft, same(initial.draft));
    expect(pending.copyWith(isRefreshingContext: false), initial);
  });

  final edited = PaymentChangeEntityFactory.makeDraft(
    groups: [
      PaymentChangeEntityFactory.makeGroup(defaultMethodId: 7),
      nonFiscal,
    ],
  );

  test(
    'initial preselects the customer and covenant before opening a group',
    () {
      expect(initial.original, same(original));
      expect(initial.context, same(original));
      expect(
        initial.selection,
        PaymentChangeOperationFactory.makeCustomerSelection(covenantId: 9),
      );
      expect(initial.draft.groups, original.groups);
      expect(initial.draft.discount, original.discount);
      expect(initial.draft.surcharge, original.surcharge);
      expect(initial.activeGroup, isNull);
      expect(initial.validationFailure, isNull);
      expect(initial.isSubmitting, isFalse);
      expect(initial.outcome, isNull);
    },
  );

  test(
    'initial keeps blocked context without inventing a selection or schedule',
    () {
      final blocked = PaymentChangeContextFactory.makeBlocked();
      final state = PaymentChangeState.initial(blocked);
      expect(state.context.reason, blocked.reason);
      expect(
        state.selection,
        PaymentChangeOperationFactory.makeOriginalSelection(),
      );
      expect(state.draft.groups, isEmpty);
      expect(state.activeGroup, isNull);
    },
  );

  test(
    'back follows Commerce group order and retains edits through customer selection',
    () {
      final selection = PaymentChangeOperationFactory.makeCustomerSelection();
      final second = initial.copyWith(
        selection: selection,
        draft: edited,
        activeGroupIndex: 1,
      );
      expect(second.activeGroup, same(nonFiscal));
      final first = second.back();
      expect(first.activeGroup, same(edited.groups.first));
      final customer = first.back();
      expect(customer.activeGroup, isNull);
      expect(customer.selection, selection);
      expect(customer.draft, same(edited));
      expect(customer.back(), same(customer));
      expect(second.activeGroupIndex, 1);
    },
  );

  test(
    'copyWith keeps refreshed options and edits separate from the snapshot',
    () {
      final refreshed = PaymentChangeContextFactory.makeEligible(
        defaultMethods: [],
        groups: original.groups,
      );
      final state = initial.copyWith(context: refreshed, draft: edited);
      expect(state.context, same(refreshed));
      expect(state.original, same(original));
      expect(state.original.defaultPaymentMethods, isNotEmpty);
      expect(initial.draft.groups.first, same(fiscal));
      expect(state.draft.groups.clear, throwsUnsupportedError);
      expect(state.copyWith(), state);
      expect(state, isNot(initial));
    },
  );

  test('cancel from either group discards the entire replacement', () {
    for (final index in [0, 1]) {
      final state = initial.copyWith(
        context: PaymentChangeContextFactory.makeEligible(
          defaultMethods: [],
          groups: original.groups,
        ),
        selection: PaymentChangeOperationFactory.makeCustomerSelection(),
        draft: edited,
        activeGroupIndex: index,
        validationFailure: PaymentChangeOperationFactory.makeFailure(),
      );
      expect(state.cancel(), initial);
      expect(state.draft, same(edited));
    }
  });

  test(
    'submission and validation updates preserve the draft and clear independently',
    () {
      final failure = PaymentChangeOperationFactory.makeFailure();
      final rejected = PaymentChangeOperationFactory.makeRejected();
      final submitting = initial.copyWith(draft: edited, isSubmitting: true);
      final failed = submitting.copyWith(
        isSubmitting: false,
        outcome: rejected,
        validationFailure: failure,
      );
      expect(submitting.isSubmitting, isTrue);
      expect(failed.isSubmitting, isFalse);
      expect(failed.validationFailure, failure);
      final corrected = failed.copyWith(annulValidationFailure: true);
      expect(corrected.validationFailure, isNull);
      expect(corrected.outcome, rejected);
      expect(
        corrected.copyWith(annulOutcome: true),
        initial.copyWith(draft: edited),
      );
    },
  );
}
