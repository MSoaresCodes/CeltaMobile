import 'dart:async';

import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/domain/repositories/repositories.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../data/sale_movement_test_factory.dart';
import '../../domain/entities/payment_change/payment_change_context_factory.dart';
import '../../domain/entities/payment_change/payment_change_operation_factory.dart';

class _Repository extends Mock implements IEcPaymentChangeRepository {}

void main() {
  final params = SaleMovementTestFactory.makeRequestParams();
  final original = PaymentChangeOperationFactory.makeOriginalSelection();
  final selected = PaymentChangeOperationFactory.makeCustomerSelection(
    customerId: 11,
  );
  final provider = paymentChangeContextControllerProvider;
  final draftProvider = paymentChangeDraftControllerProvider;
  final initial = PaymentChangeContextFactory.makeEligible();
  final changed = PaymentChangeContextFactory.makeEligible(
    customerId: 11,
    covenantId: null,
    defaultMethods: [],
  );
  late _Repository repository;
  late ProviderContainer container;
  late ProviderSubscription<AsyncValue<PaymentChangeContextState>> subscription;
  PaymentChangeContextController controller() =>
      container.read(provider.notifier);
  PaymentChangeContextState current() => container.read(provider).requireValue;
  Future<PaymentChangeContextEntity> lookup(
    PaymentChangeSelectionEntity selection,
  ) => repository.getPaymentChangeContext(params, selection);

  setUp(() {
    repository = _Repository();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        paymentChangeArgsProvider.overrideWithValue((
          enterpriseId: original.enterpriseId,
          movementId: original.movementId,
        )),
        ecRequestParamsProvider().overrideWith((ref) async => params),
        ecPaymentChangeRepositoryProvider.overrideWithValue(repository),
      ],
    );
  });

  Future<void> open(PaymentChangeContextEntity context) async {
    when(() => lookup(original)).thenAnswer((_) async => context);
    subscription = container.listen(provider, (_, _) {});
    await container.read(provider.future);
  }

  test(
    'reload fetches fresh original context after a blocked response',
    () async {
      await open(
        PaymentChangeContextFactory.makeBlocked(
          reason: PaymentChangeBlockReason.missingReadSaleCondition,
        ),
      );
      expect(current().startConditionId, isNull);
      when(() => lookup(original)).thenAnswer((_) async => initial);

      await controller().reload();
      await container.read(provider.future);

      expect(current().original, same(initial));
      expect(
        current().startConditionId,
        initial.replacementOptions!.atSightConditionId,
      );
      verify(() => lookup(original)).called(2);
    },
  );

  test(
    'reload rechecks an unavailable selection and keeps the original draft',
    () async {
      await open(initial);
      container.listen(draftProvider, (_, _) {});
      when(() => lookup(selected)).thenAnswer(
        (_) async => PaymentChangeContextFactory.makeEligible(
          customerId: 11,
          covenantId: null,
          replacementOptions:
              PaymentChangeContextFactory.makeReplacementOptions(
                unavailableReason:
                    PaymentChangeBlockReason.noEligibleReplacementMethods,
              ),
        ),
      );
      await controller().selectCustomer(11);
      expect(current().startConditionId, isNull);
      final draft = container.read(draftProvider);
      when(() => lookup(selected)).thenAnswer((_) async => changed);

      await controller().reload();

      expect(current().selection, selected);
      expect(current().original, same(initial));
      expect(
        current().startConditionId,
        changed.replacementOptions!.atSightConditionId,
      );
      expect(container.read(draftProvider), same(draft));
      verify(() => lookup(selected)).called(2);
    },
  );

  test('stopEditing clears the current selection and draft', () async {
    await open(initial);
    container.listen(draftProvider, (_, _) {});
    const failure = PaymentChangeFailureCode.movementNotFound;
    controller().stopEditing(failure);
    expect(container.read(provider).error, failure);
    expect(container.read(draftProvider), isNull);
  });
  test('build loads a fresh original after the session closes', () async {
    await open(initial);
    expect(current().original, same(initial));
    subscription.close();
    await container.pump();
    expect(container.exists(provider), isFalse);
    final next = PaymentChangeContextFactory.makeEligible(revision: 'r8');
    await open(next);
    expect(current().original, same(next));
    verify(() => lookup(original)).called(2);
  });

  test('build exposes denied access without retrying', () async {
    const denied = PaymentChangeFailureCode.accessDenied;
    when(() => lookup(original)).thenThrow(denied);
    await expectLater(container.read(provider.future), throwsA(same(denied)));
    verify(() => lookup(original)).called(1);
  });

  test('build preserves a blocked reason and prevents edits', () async {
    final blocked = PaymentChangeContextFactory.makeBlocked();
    await open(blocked);
    await controller().selectCustomer(11);
    await controller().selectCovenant(null);
    expect(current().context, same(blocked));
    verify(() => lookup(original)).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('selectCustomer respects restricted customer changes', () async {
    await open(
      PaymentChangeContextFactory.makeEligible(canChangeCustomer: false),
    );
    await controller().selectCustomer(11);
    verify(() => lookup(original)).called(1);
    verifyNoMoreInteractions(repository);
  });

  test(
    'selectCustomer clears the previous covenant and refreshes options without replacing the draft',
    () async {
      await open(initial);
      container.listen(draftProvider, (_, _) {});
      final draft = container.read(draftProvider)!.draft;
      when(() => lookup(selected)).thenAnswer((_) async => changed);
      final pending = controller().selectCustomer(11);
      expect(container.read(provider).isLoading, isTrue);
      await pending;
      expect(container.read(provider).isLoading, isFalse);
      expect(current().selection, selected);
      expect(current().context, same(changed));
      expect(current().original, same(initial));
      expect(container.read(draftProvider)!.draft, same(draft));
      verify(() => lookup(selected)).called(1);
    },
  );

  test(
    'selectCustomer sends the covenant chosen in the search results',
    () async {
      await open(initial);
      final selection = current().selection;
      when(() => lookup(selection)).thenAnswer((_) async => initial);

      await controller().selectCustomer(
        selection.customerId!,
        covenantId: selection.covenantId,
      );

      expect(current().selection.covenantId, initial.covenantId);
      verify(() => lookup(selection)).called(1);
    },
  );

  final blocked = PaymentChangeContextFactory.makeBlocked(
    reason: PaymentChangeBlockReason.customerSaleBlocked,
    saleBlockDescription: 'BLOQUEIO POR ATRASO',
  );

  test('a blocked original customer cannot start a payment change', () async {
    await open(blocked);
    expect(current().startConditionId, isNull);
    expect(container.read(draftProvider), isNull);
  });

  test('a blocked replacement keeps the customer and draft', () async {
    await open(initial);
    container.listen(draftProvider, (_, _) {});
    final draft = container.read(draftProvider)!;
    when(() => lookup(selected)).thenAnswer((_) async => blocked);

    await controller().selectCustomer(11);

    expect(current().context, same(initial));
    expect(current().rejectedSelection, same(blocked));
    expect(container.read(draftProvider), same(draft));
  });

  test(
    'reload stops editing when the current customer becomes blocked',
    () async {
      await open(initial);
      when(() => lookup(selected)).thenAnswer((_) async => changed);
      await controller().selectCustomer(11);
      when(() => lookup(selected)).thenAnswer((_) async => blocked);

      await controller().reload();

      expect(current().context, same(blocked));
      expect(current().startConditionId, isNull);
      expect(container.read(draftProvider), isNull);
    },
  );

  test(
    'selectCustomer keeps the last valid selection after a rejected covenant',
    () async {
      await open(initial);
      final rejected = PaymentChangeOperationFactory.makeCustomerSelection(
        customerId: 11,
        covenantId: 20,
      );
      when(() => lookup(rejected)).thenAnswer(
        (_) async => PaymentChangeContextFactory.makeBlocked(
          reason: PaymentChangeBlockReason.invalidCovenant,
        ),
      );
      when(() => lookup(selected)).thenAnswer((_) async => changed);

      await controller().selectCustomer(11, covenantId: 20);

      expect(current().context, same(initial));
      expect(current().context.canChangeCustomer, isTrue);
      expect(
        current().selectionFailure,
        PaymentChangeBlockReason.invalidCovenant,
      );

      await controller().selectCustomer(11);

      expect(current().context, same(changed));
      expect(current().selectionFailure, isNull);
    },
  );

  test(
    'selectCovenant clears and restores the link for the same customer',
    () async {
      await open(initial);
      final cleared = PaymentChangeOperationFactory.makeCustomerSelection();
      final linked = current().selection;
      when(() => lookup(cleared)).thenAnswer(
        (_) async => PaymentChangeContextFactory.makeEligible(covenantId: null),
      );
      when(() => lookup(linked)).thenAnswer((_) async => initial);
      await controller().selectCovenant(null);
      expect(current().selection, cleared);
      await controller().selectCovenant(9);
      expect(current().selection, linked);
      verify(() => lookup(cleared)).called(1);
      verify(() => lookup(linked)).called(1);
    },
  );

  test(
    'selectCustomer ignores a late failure after a newer selection',
    () async {
      await open(initial);
      final started = Completer<void>();
      final response = Completer<PaymentChangeContextEntity>();
      when(() => lookup(selected)).thenAnswer((_) {
        started.complete();
        return response.future;
      });
      final first = controller().selectCustomer(11);
      await started.future;
      final newer = PaymentChangeOperationFactory.makeCustomerSelection(
        customerId: 12,
      );
      when(() => lookup(newer)).thenAnswer(
        (_) async => PaymentChangeContextFactory.makeEligible(
          customerId: 12,
          covenantId: null,
        ),
      );
      await controller().selectCustomer(12);
      response.completeError(Exception('late failure'));
      await first;
      expect(current().selection, newer);
    },
  );

  test(
    'selectCustomer keeps current methods after late options arrive',
    () async {
      await open(initial);
      final started = Completer<void>();
      final response = Completer<PaymentChangeContextEntity>();
      when(() => lookup(selected)).thenAnswer((_) {
        started.complete();
        return response.future;
      });
      final first = controller().selectCustomer(11);
      await started.future;

      final newer = PaymentChangeOperationFactory.makeCustomerSelection(
        customerId: 12,
      );
      final methods = PaymentChangeContextFactory.makeReplacementMethods(
        manualMethods: [
          PaymentChangeContextFactory.makeReplacementMethod(67, 'Boleto'),
        ],
      );
      when(() => lookup(newer)).thenAnswer(
        (_) async => PaymentChangeContextFactory.makeEligible(
          customerId: 12,
          covenantId: null,
          replacementOptions:
              PaymentChangeContextFactory.makeReplacementOptions(
                groups: [methods],
              ),
        ),
      );
      await controller().selectCustomer(12);
      response.complete(
        PaymentChangeContextFactory.makeEligible(
          customerId: 11,
          covenantId: null,
        ),
      );
      await first;

      expect(current().selection, newer);
      expect(current().replacementMethodsFor(methods.representation), methods);
      expect(current().replacementUnavailableReason, isNull);
    },
  );

  test(
    'selectCustomer reloads the original when the sale revision changes',
    () async {
      await open(initial);
      final fresh = PaymentChangeContextFactory.makeEligible(revision: 'r8');
      when(() => lookup(selected)).thenAnswer(
        (_) async => PaymentChangeContextFactory.makeEligible(
          revision: 'r8',
          customerId: 11,
          covenantId: null,
        ),
      );
      when(() => lookup(original)).thenAnswer((_) async => fresh);
      await controller().selectCustomer(11);
      expect(current().original, same(fresh));
      expect(current().selection.customerId, fresh.customer!.id);
      expect(
        current().validationFailure,
        PaymentChangeFailureCode.staleRevision,
      );
      verify(() => lookup(original)).called(2);
    },
  );

  test('selectCustomer ignores a refresh completed after disposal', () async {
    await open(initial);
    final started = Completer<void>();
    final response = Completer<PaymentChangeContextEntity>();
    when(() => lookup(selected)).thenAnswer((_) {
      started.complete();
      return response.future;
    });
    final pending = controller().selectCustomer(11);
    await started.future;
    subscription.close();
    await container.pump();
    response.complete(changed);
    await pending;
    expect(container.exists(provider), isFalse);
  });

  test('resetSelection restores the original customer and covenant', () async {
    await open(initial);
    when(() => lookup(selected)).thenAnswer((_) async => changed);
    await controller().selectCustomer(11);
    controller().resetSelection();
    expect(current().context, same(initial));
    expect(
      current().selection,
      PaymentChangeOperationFactory.makeCustomerSelection(covenantId: 9),
    );
  });
}
