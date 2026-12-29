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

void main() {
  final params = SaleMovementTestFactory.makeRequestParams();
  final original = PaymentChangeOperationFactory.makeOriginalSelection();
  final provider = paymentChangeContextControllerProvider;
  late _Repository repository;
  late ProviderContainer container;
  final editor = paymentChangeEditorControllerProvider;
  PaymentChangeEditorController controller() => container.read(editor.notifier);
  final draftProvider = paymentChangeDraftControllerProvider;
  PaymentChangeDraftState current() => container.read(draftProvider)!;
  PaymentChangeDraftController edits() =>
      container.read(draftProvider.notifier);
  Future<PaymentChangeContextEntity> lookup(
    PaymentChangeSelectionEntity selection,
  ) => repository.getPaymentChangeContext(params, selection);

  setUp(() {
    repository = _Repository();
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
      ],
    );
  });

  Future<void> open(PaymentChangeContextEntity context) async {
    when(() => lookup(original)).thenAnswer((_) async => context);
    container.listen(provider, (_, _) {});
    container.listen(editor, (_, _) {});
    await container.read(provider.future);
    (edits() as PaymentChangeDraftTestController).seedProposal(context.groups);
  }

  test(
    'refreshing unchanged request parameters preserves the ERP review',
    () async {
      final input = PaymentChangeOperationFactory.makeSave(
        fullyAllocated: true,
        allocationId: 0,
      );
      await open(
        PaymentChangeContextFactory.makeEligible(groups: input.draft.groups),
      );
      edits().openGroup(.first);
      when(
        () => repository.previewPayments(params, input),
      ).thenAnswer((_) async => input.draft);
      await controller().prepareReview();
      final reviewed = current();
      expect(reviewed.step, PaymentDraftStep.review);

      container.invalidate(ecRequestParamsProvider());
      await container.read(ecRequestParamsProvider().future);
      await container.pump();
      expect(current(), same(reviewed));
      expect(
        container.read(paymentChangePreviewControllerProvider).value,
        same(input.draft),
      );
      verify(() => lookup(original)).called(1);
    },
  );

  test('unchanged payments can be reviewed again from customer', () async {
    final input = PaymentChangeOperationFactory.makeSave(
      fullyAllocated: true,
      allocationId: 0,
    );
    await open(
      PaymentChangeContextFactory.makeEligible(groups: input.draft.groups),
    );
    final session = container.read(provider).requireValue;
    edits().openGroup(.first);
    edits().goBackTo(.customer);
    edits().startPayments();
    expect(current().step, PaymentDraftStep.installments);
    expect(current().canResumeReview(session), isTrue);
    edits().goBackTo(.customer);
    expect(current().resumablePosition, PaymentGroupPosition.first);
    expect(current().canResumeReview(session), isTrue);
    edits().openGroup(current().resumablePosition!);
    expect(current().step, PaymentDraftStep.payments);
    when(
      () => repository.previewPayments(params, input),
    ).thenAnswer((_) async => input.draft);
    expect(await controller().prepareReview(), same(input.draft));
    expect(current().step, PaymentDraftStep.review);
  });

  test(
    'prepareReview displays ERP dates and keeps the original draft for save',
    () async {
      final input = PaymentChangeOperationFactory.makeSave(
        fullyAllocated: true,
        allocationId: 0,
      );
      await open(
        PaymentChangeContextFactory.makeEligible(groups: input.draft.groups),
      );
      edits().openGroup(.first);
      final preview = PaymentChangeEntityFactory.makeDraft(
        groups: [
          for (final group in input.draft.groups)
            PaymentChangeEntityFactory.makeGroup(
              representation: group.representation,
              portions: [
                PaymentChangeEntityFactory.makePortion(
                  id: 0,
                  dueDate: DateTime(2026, 11, 30),
                  allocations: group.portions.single.allocations,
                ),
              ],
            ),
        ],
      );
      when(
        () => repository.previewPayments(params, input),
      ).thenAnswer((_) async => preview);

      expect(await controller().prepareReview(), same(preview));
      expect(current().step, PaymentDraftStep.review);
      edits().goBackTo(.payments);
      expect(current().step, PaymentDraftStep.payments);
      edits().openGroup(.second);
      await container.pump();
      expect(
        container.read(paymentChangePreviewControllerProvider).value,
        same(preview),
      );
      expect(await controller().prepareReview(), same(preview));
      expect(current().step, PaymentDraftStep.review);
      edits().goBackTo(.installments);
      expect(current().step, PaymentDraftStep.installments);
      expect(current().activePosition, PaymentGroupPosition.second);
      expect(current().draft, input.draft);
      verify(() => repository.previewPayments(params, input)).called(1);
      verifyNever(() => repository.changePayments(params, input));
    },
  );

  test(
    'prepareReview stays in the editor when Commerce rejects the draft',
    () async {
      final input = PaymentChangeOperationFactory.makeSave(
        fullyAllocated: true,
        allocationId: 0,
      );
      await open(
        PaymentChangeContextFactory.makeEligible(groups: input.draft.groups),
      );
      edits().openGroup(.first);
      when(
        () => repository.previewPayments(params, input),
      ).thenThrow(PaymentChangeFailureCode.invalidAllocation);

      expect(await controller().prepareReview(), isNull);
      expect(
        container.read(paymentChangePreviewControllerProvider).error,
        PaymentChangeFailureCode.invalidAllocation,
      );
      expect(current().draft, input.draft);
      when(
        () => repository.previewPayments(params, input),
      ).thenAnswer((_) async => input.draft);
      expect(controller().canReview, isTrue);
      expect(await controller().prepareReview(), input.draft);
      expect(
        container.read(paymentChangePreviewControllerProvider).hasError,
        isFalse,
      );
      verify(() => repository.previewPayments(params, input)).called(2);
    },
  );

  for (final navigate in [true, false]) {
    test(
      'Review ignores duplicate taps and late previews after ${navigate ? "navigation" : "edits"}',
      () async {
        final input = PaymentChangeOperationFactory.makeSave(
          fullyAllocated: true,
          allocationId: 0,
        );
        await open(
          PaymentChangeContextFactory.makeEligible(groups: input.draft.groups),
        );
        edits().openGroup(.first);
        final started = Completer<void>();
        final response = Completer<PaymentChangeDraftEntity>();
        when(() => repository.previewPayments(params, input)).thenAnswer((_) {
          started.complete();
          return response.future;
        });
        expect(controller().canReview, isTrue);
        final pending = controller().prepareReview();
        await started.future;
        expect(controller().canReview, isFalse);
        expect(await controller().prepareReview(), isNull);
        if (navigate) {
          edits().openGroup(null);
        } else {
          edits().updateAllocations(current().activeGroup!.portions.single, []);
        }
        response.complete(input.draft);
        expect(await pending, isNull);
        expect(
          container.read(paymentChangePreviewControllerProvider).requireValue,
          isNull,
        );
        verify(() => repository.previewPayments(params, input)).called(1);
      },
    );
  }

  test(
    'Review blocks offsetting installment balances even when the group balances',
    () async {
      final group = PaymentChangeEntityFactory.makeGroup(
        dueCents: 4000,
        portions: [
          for (final amount in [1900, 2100])
            PaymentChangeEntityFactory.makePortion(
              amountCents: 2000,
              allocations: [
                PaymentChangeEntityFactory.makeAllocation(amountCents: amount),
              ],
            ),
        ],
      );
      await open(PaymentChangeContextFactory.makeEligible(groups: [group]));
      edits().openGroup(.first);
      expect(group.paymentBalanceCents, 0);
      expect(controller().canReview, isFalse);
      expect(await controller().prepareReview(), isNull);
      verify(() => lookup(original)).called(1);
      verifyNoMoreInteractions(repository);
    },
  );

  for (final (count, day, interval, conditionId) in [
    (1, 18, null, 18),
    (1, 25, null, 23),
    (2, 18, 14, 23),
  ]) {
    test(
      'generates $count rows from day $day using condition $conditionId',
      () async {
        final other = PaymentChangeEntityFactory.makeGroup(
          representation: PaymentChangeRepresentation.nonFiscal,
        );
        final sale = PaymentChangeContextFactory.makeEligible(
          groups: [PaymentChangeEntityFactory.makeGroup(), other],
        );
        await open(sale);
        edits().openGroup(.first);
        final schedule = PaymentChangeOperationFactory.makeReplacementSchedule(
          count: count,
          firstDueDate: DateTime(2026, 11, day),
          intervalDays: interval,
        );
        final request = PaymentChangeOperationFactory.makeGeneration(
          covenantId: 9,
          conditionId: conditionId,
          replacementSchedule: schedule,
          discount: sale.discount,
        );
        final generated = PaymentChangeEntityFactory.makeGroup(
          conditionId: conditionId,
          portions: [
            for (var i = 0; i < count; i++)
              PaymentChangeEntityFactory.makePortion(
                id: 0,
                dueDate: DateTime(2026, 11, day + i * (interval ?? 0)),
                amountCents: 4190 ~/ count,
                allocations: [],
              ),
          ],
        );
        when(
          () => repository.generatePaymentInstallments(params, request),
        ).thenAnswer((_) async => generated);

        expect(await controller().generateInstallments(schedule), isTrue);
        expect(current().draft.groups, [generated, other]);
        expect(container.read(provider).requireValue.original, same(sale));
        verify(
          () => repository.generatePaymentInstallments(params, request),
        ).called(1);
      },
    );
  }

  test(
    'generation requires both condition roles before calling Commerce',
    () async {
      final sale = PaymentChangeContextFactory.makeEligible(
        replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
          manualConditionId: null,
        ),
      );
      await open(sale);
      edits().openGroup(.first);
      final before = current();
      final schedule = PaymentChangeOperationFactory.makeReplacementSchedule();
      expect(await controller().generateInstallments(schedule), isFalse);
      expect(current(), same(before));
      expect(
        container.read(editor).error,
        PaymentChangeFailureCode.invalidResponse,
      );
      verify(() => lookup(original)).called(1);
      verifyNoMoreInteractions(repository);
    },
  );

  test('incomplete regeneration preserves the accepted allocations', () async {
    await open(PaymentChangeContextFactory.makeEligible());
    edits().openGroup(.first);
    edits().goBackTo(.installments);
    final before = current();
    final schedule = PaymentChangeOperationFactory.makeReplacementSchedule();
    final request = PaymentChangeOperationFactory.makeGeneration(
      covenantId: 9,
      conditionId: 23,
      replacementSchedule: schedule,
      discount: before.draft.discount,
    );
    when(
      () => repository.generatePaymentInstallments(params, request),
    ).thenAnswer(
      (_) async =>
          PaymentChangeEntityFactory.makeGroup(conditionId: 23, portions: []),
    );
    expect(await controller().generateInstallments(schedule), isFalse);
    expect(
      container.read(editor).error,
      PaymentChangeFailureCode.invalidResponse,
    );
    expect(current(), same(before));
    edits().openGroup(.first);
    expect(current().canAllocate, isTrue);
    expect(current().draft, same(before.draft));
  });

  test('generation failure preserves the active proposal', () async {
    await open(PaymentChangeContextFactory.makeEligible());
    edits().openGroup(.first);
    final before = current();
    final schedule = PaymentChangeOperationFactory.makeReplacementSchedule();
    final request = PaymentChangeOperationFactory.makeGeneration(
      covenantId: 9,
      conditionId: 23,
      replacementSchedule: schedule,
      discount: before.draft.discount,
    );
    when(
      () => repository.generatePaymentInstallments(params, request),
    ).thenThrow(PaymentChangeFailureCode.staleRevision);
    expect(await controller().generateInstallments(schedule), isFalse);
    expect(current(), same(before));
    expect(
      container.read(editor).error,
      PaymentChangeFailureCode.staleRevision,
    );
  });

  test(
    'generation ignores a response after leaving the active group',
    () async {
      await open(PaymentChangeContextFactory.makeEligible());
      edits().openGroup(.first);
      final schedule = PaymentChangeOperationFactory.makeReplacementSchedule();
      final request = PaymentChangeOperationFactory.makeGeneration(
        covenantId: 9,
        conditionId: 23,
        replacementSchedule: schedule,
        discount: current().draft.discount,
      );
      final started = Completer<void>();
      final response = Completer<PaymentChangeGroupEntity>();
      when(
        () => repository.generatePaymentInstallments(params, request),
      ).thenAnswer((_) {
        started.complete();
        return response.future;
      });
      final pending = controller().generateInstallments(schedule);
      await started.future;
      expect(await controller().generateInstallments(schedule), isFalse);
      edits().openGroup(null);
      final before = current();
      response.complete(PaymentChangeEntityFactory.makeGroup(conditionId: 23));

      expect(await pending, isFalse);
      expect(current(), same(before));
    },
  );

  test(
    'at sight converts 58 and 37 to a single 95 installment without changing the original',
    () async {
      final sale = PaymentChangeContextFactory.makeEligible(
        groups: [
          PaymentChangeEntityFactory.makeGroup(
            conditionId: 4,
            dueCents: 9500,
            portions: [
              PaymentChangeEntityFactory.makePortion(
                amountCents: 5800,
                allocations: [],
              ),
              PaymentChangeEntityFactory.makePortion(
                id: 32,
                amountCents: 3700,
                allocations: [
                  PaymentChangeEntityFactory.makeAllocation(amountCents: 3700),
                ],
              ),
            ],
          ),
        ],
        conditions: [
          PaymentChangeContextFactory.makeCondition(
            internalReadSale: false,
            isAtSight: true,
          ),
        ],
      );
      await open(sale);
      edits().openGroup(.first);
      expect(current().activeGroup!.paidCents, 3700);
      edits().applyImmediatePayment();
      verify(() => lookup(original)).called(1);
      verifyNoMoreInteractions(repository);
      final group = current().activeGroup!;
      expect(group.conditionId, 5);
      expect(group.defaultMethodId, isNull);
      expect(group.paidCents, 0);
      expect(group.portions.single.allocations, isEmpty);
      expect(group.portions.single.dueDate, group.baseDate);
      expect(group.portions.single.amountCents, 9500);
      expect(current().totalsMatch, isFalse);
      expect(sale.groups.single.portions.length, 2);
      edits().editSchedule(
        portions: [group.portions.single.withPaymentMethod(1)],
      );
      expect(current().totalsMatch, isTrue);
    },
  );

  for (final discountValue in [null, 0, 250]) {
    test(
      'Recalculation applies a 10% discount with initial discount $discountValue before Review',
      () async {
        final sale = PaymentChangeContextFactory.makeEligible(
          discountValue: discountValue,
        );
        await open(sale);
        edits().openGroup(.first);
        final discount = PaymentChangeEntityFactory.makeAdjustment(
          value: 1000,
          type: PaymentChangeAdjustmentType.percentage,
        );
        final request = PaymentChangeOperationFactory.makeGeneration(
          covenantId: 9,
          amountOnly: true,
          discount: discount,
        );
        when(
          () => repository.generatePaymentInstallments(params, request),
        ).thenAnswer(
          (_) async => PaymentChangeEntityFactory.makeGroup(
            dueCents: 3771,
            portions: [],
          ),
        );
        controller().updateDiscountOrSurcharge(discount, discount: true);
        expect(current().activeDueCents, isNull);
        expect(container.read(editor).isLoading, isFalse);
        verifyNever(
          () => repository.generatePaymentInstallments(params, request),
        );
        expect(controller().canReview, isFalse);
        expect(await controller().prepareReview(), isNull);
        verifyNever(
          () => repository.generatePaymentInstallments(params, request),
        );
        final applying = controller().recalculate();
        expect(container.read(editor).isLoading, isTrue);
        await applying;
        expect(container.read(editor).isLoading, isFalse);
        expect(current().draft.discount, discount);
        expect(current().activeDueCents, 3771);
        expect(current().generatedGroups, isEmpty);
        expect(current().canAllocate, isFalse);
        expect(edits().applyGeneratedSchedule(current().activeGroup!), isTrue);
        expect(
          current().activeGroup!.portions.single.dueDate,
          sale.groups.single.portions.single.dueDate,
        );
        expect(current().activeGroup!.fullyPaid, isFalse);
        edits().editSchedule(
          portions: [PaymentChangeEntityFactory.makePortion(amountCents: 1000)],
        );
        expect(current().activeGroup!.fullyPaid, isFalse);
        edits().editSchedule(
          portions: [
            PaymentChangeEntityFactory.makePortion(
              amountCents: 3771,
              allocations: [
                PaymentChangeEntityFactory.makeAllocation(amountCents: 3771),
              ],
            ),
          ],
        );
        expect(current().activeGroup!.fullyPaid, isTrue);
        controller().updateDiscountOrSurcharge(discount, discount: true);
        final input = PaymentChangeOperationFactory.makeSave(
          draft: current().draft,
        );
        when(
          () => repository.previewPayments(params, input),
        ).thenAnswer((_) async => input.draft);
        expect(await controller().prepareReview(), input.draft);
        verify(() => repository.previewPayments(params, input)).called(1);
        verify(
          () => repository.generatePaymentInstallments(params, request),
        ).called(1);
        if ((discountValue ?? 0) == 0) {
          controller().updateDiscountOrSurcharge(
            PaymentChangeEntityFactory.makeAdjustment(value: 0),
            discount: true,
          );
          expect(current().activeDueCents, sale.groups.single.dueCents);
          expect(current().activeGroup!.portions.single.amountCents, 4190);
          expect(current().activeGroup!.fullyPaid, isFalse);
          verifyNever(
            () => repository.generatePaymentInstallments(
              params,
              PaymentChangeOperationFactory.makeGeneration(
                covenantId: 9,
                amountOnly: true,
                discount: sale.discount,
              ),
            ),
          );
        }
      },
    );
  }

  group('schedule editor', () {
    final fiscal = PaymentChangeEntityFactory.makeGroup(defaultMethodId: 8);
    final other = PaymentChangeEntityFactory.makeGroup(
      representation: PaymentChangeRepresentation.nonFiscal,
    );
    final context = PaymentChangeContextFactory.makeEligible(
      groups: [fiscal, other],
      conditions: [
        PaymentChangeContextFactory.makeCondition(internalReadSale: false),
      ],
    );
    final generated = PaymentChangeEntityFactory.makeGroup(
      dueCents: 4440,
      portions: [
        PaymentChangeEntityFactory.makePortion(
          id: 0,
          amountCents: 4440,
          allocations: [],
        ),
      ],
    );
    setUp(() async {
      await open(context);
      edits().openGroup(.first);
    });

    test(
      'Recalculation keeps both groups pending on failure and retries the surcharge together',
      () async {
        final surcharge = PaymentChangeEntityFactory.makeAdjustment(value: 500);
        Future<PaymentChangeGroupEntity> calculate(
          PaymentChangeGroupEntity group,
        ) => repository.generatePaymentInstallments(
          params,
          PaymentChangeOperationFactory.makeGeneration(
            covenantId: 9,
            amountOnly: true,
            representation: group.representation,
            discount: context.discount,
            surcharge: surcharge,
          ),
        );
        when(() => calculate(fiscal)).thenAnswer((_) async => generated);
        when(
          () => calculate(other),
        ).thenThrow(PaymentChangeFailureCode.invalidAdjustment);
        controller().updateDiscountOrSurcharge(surcharge, discount: false);
        await controller().recalculate();
        expect(current().activeDueCents, isNull);
        expect(current().totalsMatch, isFalse);
        expect(
          container.read(editor).error,
          PaymentChangeFailureCode.invalidAdjustment,
        );
        final edited = PaymentChangeEntityFactory.makePortion(
          amountCents: 1000,
        );
        expect(current().activeGroup!.dueCents, fiscal.dueCents);
        expect(current().totalsMatch, isFalse);
        when(() => calculate(other)).thenAnswer(
          (_) async => PaymentChangeEntityFactory.makeGroup(
            representation: other.representation,
            dueCents: 4400,
            portions: [],
          ),
        );
        edits().editSchedule(portions: [edited]);
        edits().openGroup(.second);
        expect(container.read(editor).isLoading, isFalse);
        await controller().recalculate();
        expect(current().activePosition, PaymentGroupPosition.second);
        expect(current().activeGroup!.fullyPaid, isFalse);
        expect(current().draft.groups.map((g) => g.dueCents), [4440, 4400]);
        expect(current().activeDueCents, 4400);
        expect(current().draft.groups.first.portions.single.amountCents, 4440);
        expect(
          current().draft.groups.first.defaultMethodId,
          fiscal.defaultMethodId,
        );
        expect(current().draft.groups.last.portions.single.amountCents, 4400);
        expect(current().groupsNeedingRecalculation, isEmpty);
      },
    );
  });
}
