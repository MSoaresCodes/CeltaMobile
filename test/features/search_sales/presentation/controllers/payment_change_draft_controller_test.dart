import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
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

  test(
    'clearing payments keeps the row until the installment is explicitly removed',
    () async {
      final rows = [
        for (final (id, day, amounts) in [
          (1, 16, [700]),
          (2, 31, [1000, 7100]),
          (3, 47, [700]),
        ])
          PaymentChangeEntityFactory.makePortion(
            id: id,
            dueDate: DateTime(2026, 12, day),
            amountCents: amounts.reduce((a, b) => a + b),
            allocations: [
              for (final amount in amounts)
                PaymentChangeEntityFactory.makeAllocation(amountCents: amount),
            ],
          ),
      ];
      await open(
        PaymentChangeContextFactory.makeEligible(
          groups: [
            PaymentChangeEntityFactory.makeGroup(
              conditionId: 9,
              dueCents: 9500,
              portions: rows,
            ),
          ],
        ),
      );
      edits().openGroup(0);
      edits().updateAllocations(rows[1], [rows[1].allocations.last]);
      expect(current().activeGroup!.portions, hasLength(3));
      expect(current().activeGroup!.portions.first, rows.first);
      expect(current().activeGroup!.portions.last, rows.last);
      edits().updateAllocations(rows[1], []);
      expect(current().activeGroup!.portions[1].allocations, [
        rows[1].allocations.last,
      ]);
      final second = current().activeGroup!.portions[1];
      final newMethod = PaymentChangeEntityFactory.makeAllocation(
        id: 0,
        methodId: 17,
        amountCents: 1000,
      );
      edits().updateAllocations(second, [...second.allocations, newMethod]);
      expect(current().activeGroup!.portions.first, rows.first);
      expect(current().activeGroup!.portions[1].allocations, [
        rows[1].allocations.last,
        newMethod,
      ]);
      edits().updateAllocations(current().activeGroup!.portions[1], []);
      expect(current().activeGroup!.portions, hasLength(3));
      expect(current().activeGroup!.portions[1].allocations, isEmpty);
      edits().removeInstallment(1);
      final group = current().activeGroup!;
      expect(group.conditionId, 5);
      expect(group.portions.map((p) => p.id), [1, 3]);
      expect(group.portions.first.amountCents, 8800);
      expect(group.portions.first.allocations, rows.first.allocations);
      expect(group.portions.last, rows.last);
      expect(current().totalsMatch, isFalse);
      edits().updateAllocations(current().activeGroup!.portions.first, [
        ...rows.first.allocations,
        PaymentChangeEntityFactory.makeAllocation(amountCents: 8100),
      ]);
      expect(current().totalsMatch, isTrue);
      edits().removeInstallment(0);
      edits().updateAllocations(current().activeGroup!.portions.first, []);
      edits().removeInstallment(0);
      expect(current().activeGroup!.portions.single.amountCents, 9500);
      expect(current().activeGroup!.portions.single.allocations, isEmpty);
      expect(rows[1].allocations, hasLength(2));
    },
  );

  test(
    'startPayments assigns both installments to the covenant and restores cards on deselection',
    () async {
      final rows = [
        for (final id in [31, 32])
          PaymentChangeEntityFactory.makePortion(
            id: id,
            amountCents: 4750,
            allocations: [
              PaymentChangeEntityFactory.makeAllocation(
                id: id,
                amountCents: 4750,
              ),
            ],
          ),
      ];
      final group = PaymentChangeEntityFactory.makeGroup(
        dueCents: 9500,
        portions: rows,
      );
      final sale = PaymentChangeContextFactory.makeEligible(
        groups: [group],
        covenantId: null,
      );
      await open(sale);
      final selected = PaymentChangeContextFactory.makeEligible(
        groups: [group],
        installmentMethods: [
          PaymentChangeContextFactory.makeMethod(id: 7, action: 'Covenant'),
        ],
      );
      when(
        () => lookup(
          PaymentChangeOperationFactory.makeCustomerSelection(covenantId: 9),
        ),
      ).thenAnswer((_) async => selected);
      await container.read(provider.notifier).selectCovenant(9);
      edits().startPayments();
      expect(PaymentReview(selected, current().draft).covenantCents, 9500);
      expect(
        current().activeGroup!.portions.map(
          (r) => r.allocations.single.methodId,
        ),
        [7, 7],
      );
      expect(sale.groups.single.portions.first.allocations.single.methodId, 8);
      edits().openGroup(null);
      when(
        () => lookup(PaymentChangeOperationFactory.makeCustomerSelection()),
      ).thenAnswer((_) async => sale);
      await container.read(provider.notifier).selectCovenant(null);
      edits().startPayments();
      expect(current().activeGroup, group);
    },
  );

  test(
    'startPayments requires a choice between multiple covenant methods',
    () async {
      await open(PaymentChangeContextFactory.makeEligible(covenantId: null));
      final selected = PaymentChangeContextFactory.makeEligible(
        installmentMethods: [
          for (final id in [6, 7])
            PaymentChangeContextFactory.makeMethod(id: id, action: 'Covenant'),
        ],
      );
      when(
        () => lookup(
          PaymentChangeOperationFactory.makeCustomerSelection(covenantId: 9),
        ),
      ).thenAnswer((_) async => selected);
      await container.read(provider.notifier).selectCovenant(9);
      edits().startPayments();
      expect(current().activeGroup, isNull);
      edits().startPayments(covenantMethodId: 7);
      expect(
        current().activeGroup!.portions.single.allocations.single.methodId,
        7,
      );
    },
  );
  Future<void> openSchedule(PaymentChangeGroupEntity group) async {
    await open(PaymentChangeContextFactory.makeEligible(groups: [group]));
    edits().openGroup(0);
  }

  final fiscal = PaymentChangeEntityFactory.makeGroup(defaultMethodId: 8);
  test('existing installments allow only payment allocation edits', () async {
    final first = PaymentChangeEntityFactory.makePortion(allocations: []);
    final second = PaymentChangeEntityFactory.makePortion(
      id: 32,
      allocations: [],
    );
    await openSchedule(
      PaymentChangeEntityFactory.makeGroup(
        dueCents: 8380,
        portions: [first, second],
      ),
    );
    final generated = current().activeGroup!;
    expect(generated.portions, [first, second]);
    edits().editSchedule(
      portions: [
        PaymentChangeEntityFactory.makePortion(amountCents: 4000),
        second,
      ],
    );
    expect(current().activeGroup, same(generated));
    edits().editSchedule(
      portions: [
        PaymentChangeEntityFactory.makePortion(dueDate: DateTime(2027)),
        second,
      ],
    );
    expect(current().activeGroup, same(generated));
    edits().replaceGroup(0, fiscal);
    expect(current().activeGroup, same(generated));
    final partial = PaymentChangeEntityFactory.makePortion();
    edits().editSchedule(portions: [partial, second]);
    expect(current().activeGroup!.portions, [partial, second]);
    expect(current().totalsMatch, isFalse);
    final split = PaymentChangeEntityFactory.makePortion(
      allocations: [
        PaymentChangeEntityFactory.makeAllocation(),
        PaymentChangeEntityFactory.makeAllocation(
          id: 0,
          methodId: 9,
          amountCents: 2000,
        ),
      ],
    );
    edits().editSchedule(portions: [split, second]);
    expect(current().activeGroup!.portions, [split, second]);
    final changed = first.withPaymentMethod(9);
    expect(changed.allocations.single.amountCents, first.amountCents);
    expect(changed.allocations.single.methodId, 9);
    edits().editSchedule(portions: [changed, second]);
    expect(current().activeGroup!.portions, [changed, second]);
    final before = current();
    edits().updateDiscountOrSurcharge(removeDiscount: true);
    expect(current(), same(before));
  });

  test(
    'existing splits survive method changes on other installments',
    () async {
      final split = PaymentChangeEntityFactory.makePortion(
        allocations: [
          PaymentChangeEntityFactory.makeAllocation(),
          PaymentChangeEntityFactory.makeAllocation(
            id: 42,
            methodId: 9,
            amountCents: 2000,
          ),
        ],
      );
      final second = PaymentChangeEntityFactory.makePortion(
        id: 32,
        allocations: [],
      );
      await openSchedule(
        PaymentChangeEntityFactory.makeGroup(
          dueCents: 8380,
          portions: [split, second],
        ),
      );
      final changed = second.withPaymentMethod(7);
      edits().editSchedule(portions: [split, changed]);
      expect(current().activeGroup!.portions, [split, changed]);
    },
  );

  test(
    'removing a method leaves a balance until the installment is covered',
    () async {
      await openSchedule(
        PaymentChangeEntityFactory.makeGroup(
          portions: [
            fiscal.portions.single,
            PaymentChangeEntityFactory.makePortion(id: 32, allocations: []),
          ],
          dueCents: 8380,
        ),
      );
      final rows = current().activeGroup!.portions;
      final second = rows.last.withPaymentMethod(7);
      edits().editSchedule(portions: [rows.first.withAllocations([]), second]);
      expect(current().totalsMatch, isFalse);
      edits().editSchedule(portions: [rows.first.withPaymentMethod(8), second]);
      expect(current().totalsMatch, isTrue);
    },
  );

  group('schedule editor', () {
    final other = PaymentChangeEntityFactory.makeGroup(
      representation: PaymentChangeRepresentation.nonFiscal,
    );
    final context = PaymentChangeContextFactory.makeEligible(
      groups: [fiscal, other],
      conditions: [
        PaymentChangeContextFactory.makeCondition(internalReadSale: false),
      ],
    );
    setUp(() async {
      await open(context);
      edits().openGroup(0);
    });

    test('manual edits cannot add or remove installments', () {
      final first = fiscal.portions.single;
      edits().editSchedule(portions: []);
      expect(current().activeGroup, same(fiscal));
      edits().editSchedule(
        portions: [first, PaymentChangeEntityFactory.makeNewPortion()],
      );
      expect(current().activeGroup, same(fiscal));
    });

    test(
      'replaceGroup preserves the other group and ignores mismatched representations',
      () {
        edits().replaceGroup(0, other);
        expect(current().activeGroup, same(fiscal));
        final edited = PaymentChangeEntityFactory.makeGroup(defaultMethodId: 7);
        edits().replaceGroup(0, edited);
        expect(current().draft.groups, [edited, other]);
      },
    );
    test(
      'openGroup jumps from the second group to customer without losing edits',
      () {
        edits().editSchedule(defaultMethodId: 6);
        edits().openGroup(1);
        edits().editSchedule(defaultMethodId: 7);
        edits().updateDiscountOrSurcharge(
          discount: PaymentChangeEntityFactory.makeAdjustment(value: 123),
        );
        final before = current();
        edits().openGroup(null);
        expect(current().activeGroupIndex, isNull);
        expect(current().draft, same(before.draft));
        expect(
          current().groupsNeedingRecalculation,
          before.groupsNeedingRecalculation,
        );
        edits().openGroup(0);
        expect(current().activeGroup!.defaultMethodId, 6);
        edits().openGroup(1);
        expect(current().activeGroup!.defaultMethodId, 7);
      },
    );
    test(
      'applyDueAmounts ignores incomplete totals and keeps manual edits',
      () {
        edits().updateDiscountOrSurcharge(removeDiscount: true);
        edits().editSchedule(defaultMethodId: 4);
        final before = current();
        edits().applyDueAmounts({fiscal.representation: 4400});
        expect(current(), same(before));
        edits().applyDueAmounts({
          fiscal.representation: 4400,
          other.representation: 4500,
        });
        expect(current().activeGroup!.defaultMethodId, 4);
        expect(current().activeDueCents, 4400);
        expect(current().draft.groups.last.dueCents, 4500);
        expect(current().totalsMatch, isFalse);
      },
    );
    test('cancel discards edits and restores the original selection', () async {
      edits().editSchedule(defaultMethodId: 7);
      final selection = PaymentChangeOperationFactory.makeCustomerSelection(
        customerId: 11,
      );
      when(() => lookup(selection)).thenAnswer(
        (_) async => PaymentChangeContextFactory.makeEligible(
          customerId: 11,
          covenantId: null,
        ),
      );
      await container.read(provider.notifier).selectCustomer(11);
      expect(current().activeGroup!.defaultMethodId, 7);
      edits().cancel();
      expect(container.read(provider).requireValue.context, same(context));
      expect(current().activeGroup, isNull);
      expect(current().draft.groups, context.groups);
    });
    test('build resets the draft after a revision change', () async {
      edits().editSchedule(defaultMethodId: 7);
      final fresh = PaymentChangeContextFactory.makeEligible(revision: 'r8');
      when(() => lookup(original)).thenAnswer((_) async => fresh);
      await container.refresh(provider.future);
      expect(current().activeGroup, isNull);
      expect(current().draft.groups, fresh.groups);
    });
    test('openGroup selects the schedule in Commerce order', () {
      expect(current().activeGroup, same(fiscal));
      edits().openGroup(1);
      expect(current().activeGroup, same(other));
    });

    test(
      'openGroup preserves edits when returning to the previous group and customer',
      () {
        edits().openGroup(1);
        edits().editSchedule(defaultMethodId: 7);
        edits().openGroup(0);
        expect(current().activeGroup, same(fiscal));
        edits().openGroup(null);
        expect(current().activeGroup, isNull);
        expect(current().draft.groups.last.defaultMethodId, 7);
      },
    );

    test(
      'editSchedule preserves dates and updates methods, portions and allocations locally',
      () {
        final edited = PaymentChangeEntityFactory.makePortion(
          allocations: [
            PaymentChangeEntityFactory.makeAllocation(),
            PaymentChangeEntityFactory.makeAllocation(id: 0, amountCents: 2000),
          ],
        );
        edits().editSchedule(defaultMethodId: 7, portions: [edited]);
        final group = current().activeGroup!;
        expect(group.baseDate, fiscal.baseDate);
        expect(group.defaultMethodId, 7);
        expect(group.portions, [edited]);
        expect(group.portions.first.allocations.map((a) => a.id), [41, 0]);
        edits().editSchedule(portions: [edited], annulDefaultMethodId: true);
        expect(current().activeGroup!.portions, [edited]);
        expect(current().activeGroup!.defaultMethodId, isNull);
        expect(current().draft.groups.last, same(other));
        expect(
          container.read(provider).requireValue.original.groups.first,
          same(fiscal),
        );
        verify(() => lookup(original)).called(1);
        verifyNoMoreInteractions(repository);
      },
    );

    test(
      'updateDiscountOrSurcharge preserves omitted and null adjustments',
      () {
        final surcharge = PaymentChangeEntityFactory.makeAdjustment();
        edits().updateDiscountOrSurcharge(surcharge: surcharge);
        expect(current().draft.discount, context.discount);
        edits().updateDiscountOrSurcharge(surcharge: context.surcharge);
        expect(current().draft.surcharge, surcharge);
        expect(current().draft.discount, context.discount);
        edits().updateDiscountOrSurcharge(removeSurcharge: true);
        expect(current().draft.surcharge, isNull);
        expect(current().draft.discount, context.discount);
      },
    );

    test(
      'updateDiscountOrSurcharge invalidates both amounts only when values change',
      () {
        edits().updateDiscountOrSurcharge(discount: context.discount);
        expect(current().groupsNeedingRecalculation, isEmpty);
        edits().updateDiscountOrSurcharge(removeDiscount: true);
        expect(current().activeDueCents, isNull);
        expect(current().draft.groups, context.groups);
        expect(current().draft.discount?.value, 0);
        edits().openGroup(1);
        expect(current().activeDueCents, isNull);
      },
    );
  });
}
