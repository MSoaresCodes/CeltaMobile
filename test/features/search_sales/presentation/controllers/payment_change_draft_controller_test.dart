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
    setUp(() async {
      await open(context);
      edits().openGroup(0);
    });

    test(
      'availableForPortion excludes the edited installment and ignores pending totals',
      () {
        final first = PaymentChangeEntityFactory.makePortion(amountCents: 4880);
        edits().replaceGroup(
          0,
          PaymentChangeEntityFactory.makeGroup(
            dueCents: 5380,
            portions: [first],
          ),
        );
        expect(current().availableForPortion(null), 500);
        expect(current().availableForPortion(first), 5380);
        final second = PaymentChangeEntityFactory.makePortion(
          amountCents: 500,
          allocations: [],
        );
        edits().editSchedule(portions: [first, second]);
        expect(current().availableForPortion(null), 0);
        expect(current().availableForPortion(second), 500);
        edits().updateDiscountOrSurcharge(removeDiscount: true);
        expect(current().availableForPortion(null), isNull);
      },
    );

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
    test('applyGenerated preserves the default method and the other group', () {
      final generated = PaymentChangeEntityFactory.makeGroup(dueCents: 4440);
      edits().applyGenerated(generated);
      expect(current().activeDueCents, 4440);
      expect(current().activeGroup!.defaultMethodId, 8);
      expect(current().draft.groups.last, same(other));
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
      'editSchedule updates dates, methods, portions and allocations locally',
      () {
        final edited = PaymentChangeEntityFactory.makePortion(
          allocations: [
            PaymentChangeEntityFactory.makeAllocation(),
            PaymentChangeEntityFactory.makeAllocation(id: 0, amountCents: 2000),
          ],
        );
        final added = PaymentChangeEntityFactory.makeNewPortion();
        edits().editSchedule(
          baseDate: DateTime(2026, 11, 20),
          defaultMethodId: 7,
          portions: [edited, added],
        );
        final group = current().activeGroup!;
        expect(group.baseDate, DateTime.utc(2026, 11, 20));
        expect(group.defaultMethodId, 7);
        expect(group.portions, [edited, added]);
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
