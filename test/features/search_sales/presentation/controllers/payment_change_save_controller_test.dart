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
import '../../domain/entities/payment_change/payment_change_entity_factory.dart';
import '../../domain/entities/payment_change/payment_change_operation_factory.dart';

class _Repository extends Mock implements IEcPaymentChangeRepository {}

void main() {
  final params = SaleMovementTestFactory.makeRequestParams();
  final original = PaymentChangeOperationFactory.makeOriginalSelection();
  final provider = paymentChangeContextControllerProvider;

  late _Repository repository;
  late ProviderContainer container;
  final draftProvider = paymentChangeDraftControllerProvider;
  PaymentChangeDraftState current() => container.read(draftProvider)!;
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
    container.listen(provider, (_, _) {});
    container.listen(draftProvider, (_, _) {});
    await container.read(provider.future);
  }

  final saveProvider = paymentChangeSaveControllerProvider;
  final input = PaymentChangeOperationFactory.makeSave();
  final edited = input.draft.groups.first;
  final other = input.draft.groups.last;
  final context = PaymentChangeContextFactory.makeEligible(
    groups: [PaymentChangeEntityFactory.makeGroup(defaultMethodId: 7), other],
  );
  Future<void> submit({String? password}) => container
      .read(saveProvider.notifier)
      .save(editedGroup: edited, customerPassword: password);
  Future<SaleMovementItemEntity?> write() =>
      repository.changePayments(params, input);

  setUp(() {
    container.listen(saveProvider, (_, _) {});
  });

  test('build starts idle without submitting changes', () async {
    await open(context);
    expect(container.read(saveProvider).requireValue, isNull);
    expect(current().draft.groups.first.defaultMethodId, 7);
    verify(() => lookup(original)).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('save rejects a missing representation without submitting', () async {
    await open(PaymentChangeContextFactory.makeEligible(groups: [other]));
    await submit();
    expect(
      container.read(saveProvider).error,
      PaymentChangeFailureCode.invalidPaymentGroups,
    );
    verify(() => lookup(original)).called(1);
    verifyNoMoreInteractions(repository);
  });

  for (final includeSale in [true, false]) {
    test(
      'save submits the complete draft once and locks after commit with sale=$includeSale',
      () async {
        await open(context);
        final pending = Completer<SaleMovementItemEntity?>();
        final sale = includeSale
            ? PaymentChangeOperationFactory.makeUpdatedSale()
            : null;
        when(write).thenAnswer((_) => pending.future);
        final first = submit();
        expect(container.read(saveProvider).isLoading, isTrue);
        await submit();
        pending.complete(sale);
        await first;
        await submit();
        expect(container.read(saveProvider).requireValue!.sale, sale);
        expect(current().draft.groups.last, same(other));
        verify(write).called(1);
      },
    );
  }

  test(
    'save waits for explicit password submission and never reuses it',
    () async {
      await open(context);
      const requiredPassword = PaymentChangeFailureCode.passwordRequired;
      when(write).thenThrow(requiredPassword);
      await submit();
      expect(container.read(saveProvider).error, requiredPassword);
      expect(current().draft, input.draft);
      verify(write).called(1);
      const invalid = PaymentChangeFailureCode.invalidPassword;
      when(
        () =>
            repository.changePayments(params, input, customerPassword: 'test'),
      ).thenThrow(invalid);
      await submit(password: 'test');
      expect(container.read(saveProvider).error, invalid);
      verify(
        () =>
            repository.changePayments(params, input, customerPassword: 'test'),
      ).called(1);
      await submit();
      verify(write).called(1);
    },
  );

  for (final code in [
    PaymentChangeFailureCode.accessDenied,
    PaymentChangeFailureCode.movementNotFound,
    PaymentChangeFailureCode.unsupportedPrecision,
    PaymentChangeFailureCode.invalidTotals,
  ]) {
    test('save handles $code without retrying', () async {
      await open(context);
      when(write).thenThrow(code);
      await submit();
      expect(container.read(saveProvider).error, code);
      if (code == PaymentChangeFailureCode.accessDenied ||
          code == PaymentChangeFailureCode.movementNotFound) {
        expect(container.read(provider).error, code);
        expect(container.read(provider).asData, isNull);
        expect(container.read(draftProvider), isNull);
        await submit();
      } else {
        expect(current().draft, input.draft);
      }
      verify(write).called(1);
    });
  }

  test('save stays locked when the post-timeout sale recheck fails', () async {
    await open(context);
    when(write).thenThrow(TimeoutException('timeout'));
    const failure = PaymentChangeFailureCode.paymentContextUnavailable;
    when(() => lookup(original)).thenThrow(failure);
    await submit();
    await expectLater(container.read(provider.future), throwsA(failure));
    await submit();
    expect(
      container.read(saveProvider).error,
      PaymentChangeFailureCode.deliveryUnknown,
    );
    verify(write).called(1);
    verify(() => lookup(original)).called(2);
    verifyNoMoreInteractions(repository);
  });

  test('save accepts explicit password submission after a challenge', () async {
    await open(context);
    when(write).thenThrow(PaymentChangeFailureCode.passwordRequired);
    await submit();
    expect(current().draft, input.draft);
    Future<SaleMovementItemEntity?> confirmed() =>
        repository.changePayments(params, input, customerPassword: 'test');
    when(confirmed).thenAnswer((_) async => null);
    await submit(password: 'test');
    expect(container.read(saveProvider).requireValue, isNotNull);
    verify(write).called(1);
    verify(confirmed).called(1);
  });
  for (final (scenario, outcome) in [
    ('conflict', PaymentChangeFailureCode.staleRevision),
    ('blocked', PaymentChangeBlockReason.saleCancelled),
    ('timeout', PaymentChangeFailureCode.deliveryUnknown),
    ('server error', PaymentChangeFailureCode.paymentChangeUnavailable),
    (
      'verification unavailable',
      PaymentChangeFailureCode.passwordVerificationUnavailable,
    ),
  ]) {
    test('save reloads and waits for reconfirmation after $scenario', () async {
      await open(context);
      final reload = Completer<PaymentChangeContextEntity>();
      when(() => lookup(original)).thenAnswer((_) => reload.future);

      when(write).thenAnswer((_) async {
        if (scenario == 'timeout') throw TimeoutException('timeout');
        throw outcome;
      });
      await submit();
      expect(container.read(saveProvider).error, outcome);
      await submit();
      container.read(provider.notifier).resetSelection();
      expect(container.read(provider).isLoading, isTrue);
      await submit();
      reload.complete(
        PaymentChangeContextFactory.makeEligible(
          revision: 'r8',
          groups: input.draft.groups,
        ),
      );
      await container.read(provider.future);
      verify(write).called(1);
      verify(() => lookup(original)).called(2);
      final updated = PaymentChangeOperationFactory.makeSave(revision: 'r8');
      when(
        () => repository.changePayments(params, updated),
      ).thenAnswer((_) async => null);
      await submit();
      verify(() => repository.changePayments(params, updated)).called(1);
    });
  }
}
