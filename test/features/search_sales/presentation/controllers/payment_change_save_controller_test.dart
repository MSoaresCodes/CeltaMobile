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
import 'payment_change_draft_test_controller.dart';

class _Repository extends Mock implements IEcPaymentChangeRepository {}

class _Sales extends Mock implements IEcSaleMovementRepository {}

void main() {
  late _Sales sales;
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
    sales = _Sales();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        draftProvider.overrideWith(PaymentChangeDraftTestController.new),
        paymentChangeArgsProvider.overrideWithValue((
          enterpriseId: original.enterpriseId,
          movementId: original.movementId,
        )),
        ecRequestParamsProvider().overrideWith((ref) async => params),
        ecPaymentChangeRepositoryProvider.overrideWithValue(repository),
        ecSaleMovementRepositoryProvider.overrideWithValue(sales),
      ],
    );
  });

  void seedProposal(List<PaymentChangeGroupEntity> groups) =>
      (container.read(draftProvider.notifier)
              as PaymentChangeDraftTestController)
          .seedProposal(groups);

  Future<void> open(PaymentChangeContextEntity context) async {
    when(() => lookup(original)).thenAnswer((_) async => context);
    container.listen(provider, (_, _) {});
    container.listen(draftProvider, (_, _) {});
    await container.read(provider.future);
    seedProposal(context.groups);
  }

  final saveProvider = paymentChangeSaveControllerProvider;
  final input = PaymentChangeOperationFactory.makeSave(
    fullyAllocated: true,
    allocationId: 0,
  );
  final edited = input.draft.groups.first;
  final other = input.draft.groups.last;
  final context = PaymentChangeContextFactory.makeEligible(
    groups: [PaymentChangeEntityFactory.makeGroup(defaultMethodId: 7), other],
    replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
      atSightConditionId: edited.conditionId,
      groups: [
        PaymentChangeContextFactory.makeReplacementMethods(
          atSightMethods: [
            PaymentChangeContextFactory.makeReplacementMethod(8, 'Cash'),
          ],
        ),
      ],
    ),
  );
  Future<bool> submit({
    String? password,
    SaleMovementQuery? detailsQuery,
  }) async {
    final draft = container.read(draftProvider);
    if (draft == null) return false;
    final edits = container.read(draftProvider.notifier);
    final active = draft.draft.groups.indexWhere(
      (group) => group.representation == edited.representation,
    );
    if (active >= 0 && draft.draft.groups[active].defaultMethodId != null) {
      edits.openGroup(PaymentGroupPosition.values[active]);
      edits.updateAllocations(
        current().activeGroup!.portions.single,
        edited.portions.single.allocations,
      );
    }
    return container
        .read(saveProvider.notifier)
        .save(
          reviewedDraft: current(),
          customerPassword: password,
          detailsQuery: detailsQuery,
        );
  }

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

  test('pending schedule edits block direct preview and save', () async {
    await open(context);
    seedProposal(input.draft.groups);
    final edits = container.read(draftProvider.notifier)..openGroup(.first);
    edits.goBackTo(.installments);
    expect(current().totalsMatch, isTrue);
    expect(current().schedulesReady, isFalse);
    final preview = paymentChangePreviewControllerProvider;
    expect(await container.read(preview.notifier).load(), isNull);
    expect(
      await container.read(saveProvider.notifier).save(reviewedDraft: current()),
      isFalse,
    );
    verify(() => lookup(original)).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('save skips a reviewed draft superseded by another edit', () async {
    await open(context);
    final edits = container.read(draftProvider.notifier)..openGroup(.first);
    final reviewedDraft = current();
    edits.updateAllocations(
      reviewedDraft.activeGroup!.portions.single,
      edited.portions.single.allocations,
    );

    await  container
        .read(saveProvider.notifier)
        .save(reviewedDraft: reviewedDraft);

    expect(container.read(saveProvider).requireValue, isNull);
    verify(() => lookup(original)).called(1);
    verifyNoMoreInteractions(repository);
  });

  test(
    'save skips an unchanged sale and a re-added identical payment',
    () async {
      await open(
        PaymentChangeContextFactory.makeEligible(groups: input.draft.groups),
      );
      await submit();
      final changes = container.read(draftProvider.notifier)..openGroup(.first);
      final row = edited.portions.single;
      changes.editSchedule(portions: [row.withAllocations([])]);
      changes.editSchedule(
        portions: [
          row.withAllocations([
            PaymentChangeEntityFactory.makeAllocation(
              id: 0,
              amountCents: row.amountCents,
            ),
          ]),
        ],
      );
      await container
          .read(saveProvider.notifier)
          .save(reviewedDraft: current());
      verify(() => lookup(original)).called(1);
      verifyNoMoreInteractions(repository);
    },
  );

  test(
    'save skips an unchanged draft containing only the other group',
    () async {
      await open(PaymentChangeContextFactory.makeEligible(groups: [other]));
      await submit();
      expect(container.read(saveProvider).requireValue, isNull);
      verify(() => lookup(original)).called(1);
      verifyNoMoreInteractions(repository);
    },
  );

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
      container
          .read(draftProvider.notifier)
          .updateReviewInput(password: 'test');
      expect(await submit(password: 'test'), isFalse);
      expect(current().password, 'test');
      expect(container.read(saveProvider).error, invalid);
      verify(
        () =>
            repository.changePayments(params, input, customerPassword: 'test'),
      ).called(1);
      await submit();
      verify(write).called(1);
      when(
        () =>
            repository.changePayments(params, input, customerPassword: 'test'),
      ).thenAnswer((_) async => null);
      expect(await submit(password: 'test'), isTrue);
      expect(current().password, isEmpty);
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
          groups: context.groups,
          replacementOptions: context.replacementOptions,
        ),
      );
      await container.read(provider.future);
      seedProposal(context.groups);
      verify(write).called(1);
      verify(() => lookup(original)).called(2);
      final updated = PaymentChangeOperationFactory.makeSave(
        revision: 'r8',
        fullyAllocated: true,
        allocationId: 0,
      );
      when(
        () => repository.changePayments(params, updated),
      ).thenAnswer((_) async => null);
      await submit();
      verify(() => repository.changePayments(params, updated)).called(1);
    });
  }
  for (final status in [200, 204]) {
    test(
      'save $status updates cached details and refreshes only for 204',
      () async {
        await open(context);
        final query = SaleMovementTestFactory.makeDetailsQuery(
          movementId: input.movementId,
        );
        final details = saleMovementDetailsProvider(query);
        final old = SaleMovementTestFactory.makeDetailsItem(
          id: input.movementId,
        );
        final sale = PaymentChangeOperationFactory.makeUpdatedSale();
        when(() => sales.search(params, query)).thenAnswer(
          (_) async => SaleMovementTestFactory.makeDetailsPage([old]),
        );
        await container.read(details.future);
        when(() => sales.search(params, query)).thenAnswer(
          (_) async => SaleMovementTestFactory.makeDetailsPage([sale]),
        );
        when(write).thenAnswer((_) async => status == 200 ? sale : null);
        await submit(detailsQuery: query);
        await container.pump();
        expect(await container.read(details.future), same(sale));
        expect(container.read(saveProvider).requireValue, isNotNull);
        verify(() => sales.search(params, query)).called(status == 200 ? 1 : 2);
        verify(write).called(1);
      },
    );
  }

  test('save remains committed when a permitted 204 refresh fails', () async {
    await open(context);
    final query = SaleMovementTestFactory.makeDetailsQuery(
      movementId: input.movementId,
    );
    final details = saleMovementDetailsProvider(query);
    container.listen(details, (_, _) {});
    when(() => sales.search(params, query)).thenAnswer(
      (_) async => SaleMovementTestFactory.makeDetailsPage([
        PaymentChangeOperationFactory.makeUpdatedSale(),
      ]),
    );
    await container.read(details.future);
    final pending = Completer<SaleMovementEntity>();
    when(() => sales.search(params, query)).thenAnswer((_) => pending.future);
    when(write).thenAnswer((_) async => null);
    await submit(detailsQuery: query);
    expect(container.read(saveProvider).requireValue!.sale, isNull);
    expect(container.read(details).isLoading, isTrue);
    await container.pump();
    pending.completeError(StateError('offline'));
    await container.pump();
    expect(container.read(details).error, isA<StateError>());
    expect(container.read(saveProvider).requireValue!.sale, isNull);
    await submit();
    verify(write).called(1);
    verify(() => sales.search(params, query)).called(2);
  });

  test('save skips 204 refresh without a details query', () async {
    await open(context);
    when(write).thenAnswer((_) async => null);
    await submit();
    await container.pump();
    expect(container.read(saveProvider).requireValue!.sale, isNull);
    verifyZeroInteractions(sales);
  });
  test(
    'save updates the submitted daily query without another search',
    () async {
      await open(context);
      final query = SaleMovementTestFactory.makeDailyQuery();
      final submitted = dailySalesQueryControllerProvider(query.enterpriseId);
      container.listen(submitted, (_, _) {});
      container
          .read(submitted.notifier)
          .search(
            billingDay: query.billingDay,
            cancelled: query.cancelled,
            couponNumber: query.documentNumber!,
          );
      final old = SaleMovementTestFactory.makeDetailsItem(id: input.movementId);
      when(
        () => sales.search(params, query),
      ).thenAnswer((_) async => SaleMovementTestFactory.makeDetailsPage([old]));
      final results = dailySalesResultsControllerProvider(query);
      container.listen(results, (_, _) {});
      await container.read(results.future);
      final sale = PaymentChangeOperationFactory.makeUpdatedSale();
      when(write).thenAnswer((_) async => sale);
      await submit();
      expect(container.read(submitted), query);
      expect(container.read(results).requireValue.items.single, same(sale));
      verify(() => sales.search(params, query)).called(1);
    },
  );
  test(
    'save rejects stale and mismatched group totals before sending',
    () async {
      await open(context);
      final changes = container.read(draftProvider.notifier);
      changes.updateDiscountOrSurcharge(removeDiscount: true);
      await submit();
      expect(
        container.read(saveProvider).error,
        PaymentChangeFailureCode.invalidTotals,
      );
      changes.applyDueAmounts({
        edited.representation: edited.dueCents,
        other.representation: other.dueCents + 1,
      });
      await submit();
      expect(
        container.read(saveProvider).error,
        PaymentChangeFailureCode.invalidTotals,
      );
      verify(() => lookup(original)).called(1);
      verifyNoMoreInteractions(repository);
    },
  );
}
