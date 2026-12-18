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
  final initial = PaymentChangeContextFactory.makeEligible();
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
  }

  for (final discountValue in [null, 0, 250]) {
    test(
      'Review applies a deferred 10% discount to a manual sale with initial discount $discountValue without replacing its schedule',
      () async {
        final sale = PaymentChangeContextFactory.makeEligible(
          discountValue: discountValue,
        );
        await open(sale);
        edits().openGroup(0);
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
        final applying = controller().prepareReview();
        expect(container.read(editor).isLoading, isTrue);
        expect(await applying, isFalse);
        expect(container.read(editor).isLoading, isFalse);
        expect(current().draft.discount, discount);
        expect(current().activeDueCents, 3771);
        expect(current().activeGroup!.portions, sale.groups.single.portions);
        expect(current().totalsMatch, isFalse);
        edits().editSchedule(
          portions: [PaymentChangeEntityFactory.makePortion(amountCents: 1000)],
        );
        expect(current().totalsMatch, isFalse);
        edits().editSchedule(
          portions: [PaymentChangeEntityFactory.makePortion(amountCents: 3771)],
        );
        expect(current().totalsMatch, isTrue);
        controller().updateDiscountOrSurcharge(discount, discount: true);
        expect(await controller().prepareReview(), isTrue);
        verify(
          () => repository.generatePaymentInstallments(params, request),
        ).called(1);
        if ((discountValue ?? 0) == 0) {
          controller().updateDiscountOrSurcharge(
            PaymentChangeEntityFactory.makeAdjustment(value: 0),
            discount: true,
          );
          expect(current().activeDueCents, sale.groups.single.dueCents);
          expect(current().activeGroup!.portions.single.amountCents, 3771);
          expect(current().totalsMatch, isFalse);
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
    final input = PaymentChangeOperationFactory.makeGeneration(
      covenantId: 9,
      discount: context.discount,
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
    Future<PaymentChangeGroupEntity> generate() =>
        repository.generatePaymentInstallments(params, input);

    setUp(() async {
      await open(context);
      edits().openGroup(0);
    });

    test(
      'generateInstallments ignores a result after the session changes customer',
      () async {
        final started = Completer<void>();
        final response = Completer<PaymentChangeGroupEntity>();
        when(generate).thenAnswer((_) {
          started.complete();
          return response.future;
        });
        final selection = PaymentChangeOperationFactory.makeCustomerSelection(
          customerId: 11,
        );
        final updated = PaymentChangeContextFactory.makeEligible(
          customerId: 11,
          covenantId: null,
        );
        when(() => lookup(selection)).thenAnswer((_) async => updated);

        final pending = controller().generateInstallments(
          confirmReplacement: true,
        );
        await started.future;
        await container.read(provider.notifier).selectCustomer(11);
        response.complete(generated);
        await pending;

        expect(container.read(provider).requireValue.selection, selection);
        expect(container.read(provider).requireValue.context, same(updated));
        expect(current().activeGroup, same(fiscal));
        expect(container.read(editor).isLoading, isFalse);
      },
    );
    test(
      'generateInstallments requires confirmation before discarding manual edits',
      () async {
        edits().editSchedule(
          portions: [PaymentChangeEntityFactory.makeNewPortion()],
        );
        final draft = current().draft;
        await controller().generateInstallments();
        expect(current().draft, same(draft));
        verifyNever(generate);
      },
    );

    test(
      'generateInstallments skips the internal read-sale condition',
      () async {
        when(() => lookup(original)).thenAnswer((_) async => initial);
        await container.refresh(provider.future);
        edits().openGroup(0);
        await controller().generateInstallments(confirmReplacement: true);
        expect(current().activeGroup, same(initial.groups.first));
        verifyNever(generate);
      },
    );

    test(
      'generateInstallments sends adjustments and refreshes only the confirmed group',
      () async {
        final surcharge = PaymentChangeEntityFactory.makeAdjustment();
        edits().updateDiscountOrSurcharge(
          removeDiscount: true,
          surcharge: surcharge,
        );
        final adjusted = PaymentChangeOperationFactory.makeGeneration(
          covenantId: 9,
          discount: PaymentChangeEntityFactory.makeAdjustment(value: 0),
          surcharge: surcharge,
        );
        when(
          () => repository.generatePaymentInstallments(params, adjusted),
        ).thenAnswer((_) async => generated);
        await controller().generateInstallments(confirmReplacement: true);
        expect(current().activeGroup!.defaultMethodId, 8);
        expect(current().activeGroup!.portions, generated.portions);
        expect(current().activeDueCents, 4440);
        expect(current().draft.groups.last, same(other));
        expect(current().groupsNeedingRecalculation, {other.representation});
        expect(container.read(editor).isLoading, isFalse);
        verify(
          () => repository.generatePaymentInstallments(params, adjusted),
        ).called(1);
      },
    );

    test(
      'generateInstallments ignores late results after a manual edit and skips duplicate requests',
      () async {
        final started = Completer<void>();
        final response = Completer<PaymentChangeGroupEntity>();
        when(generate).thenAnswer((_) {
          started.complete();
          return response.future;
        });
        final first = controller().generateInstallments(
          confirmReplacement: true,
        );
        await started.future;
        expect(container.read(editor).isLoading, isTrue);
        await controller().generateInstallments(confirmReplacement: true);
        edits().editSchedule(defaultMethodId: 7);
        response.complete(generated);
        await first;
        expect(current().activeGroup!.defaultMethodId, 7);
        expect(current().activeGroup!.portions, fiscal.portions);
        expect(container.read(editor).isLoading, isFalse);
        verify(generate).called(1);
      },
    );

    test(
      'generateInstallments preserves the draft on a typed rejection',
      () async {
        const failure = PaymentChangeFailureCode.unsupportedPrecision;
        when(generate).thenThrow(failure);
        final draft = current().draft;
        await controller().generateInstallments(confirmReplacement: true);
        expect(current().draft, same(draft));
        expect(container.read(editor).error, failure);
        expect(container.read(editor).isLoading, isFalse);
      },
    );

    test(
      'generateInstallments reloads context after a revision conflict',
      () async {
        final fresh = PaymentChangeContextFactory.makeEligible(revision: 'r8');
        when(() => lookup(original)).thenAnswer((_) async => fresh);
        when(generate).thenThrow(PaymentChangeFailureCode.staleRevision);
        await controller().generateInstallments(confirmReplacement: true);
        await container.read(provider.future);
        expect(container.read(provider).requireValue.original, same(fresh));
        expect(current().activeGroup, isNull);
        verify(generate).called(1);
      },
    );
    test(
      'Review keeps both groups pending on failure and retries the surcharge together',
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
        expect(await controller().prepareReview(), isFalse);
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
        edits().openGroup(1);
        expect(container.read(editor).isLoading, isFalse);
        expect(await controller().prepareReview(), isFalse);
        expect(current().activeGroupIndex, 0);
        expect(current().totalsMatch, isFalse);
        expect(current().draft.groups.map((g) => g.dueCents), [4440, 4400]);
        expect(current().activeDueCents, 4440);
        expect(current().activeGroup!.portions, [edited]);
        expect(current().activeGroup!.defaultMethodId, fiscal.defaultMethodId);
        expect(current().draft.groups.last.portions, other.portions);
        expect(current().groupsNeedingRecalculation, isEmpty);
      },
    );
  });
}
