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
        final failure = PaymentChangeOperationFactory.makeFailure();
        when(generate).thenThrow(
          PaymentChangeResponseException(statusCode: 422, failure: failure),
        );
        final draft = current().draft;
        await controller().generateInstallments(confirmReplacement: true);
        expect(current().draft, same(draft));
        expect(
          (container.read(editor).error as PaymentChangeResponseException)
              .failure,
          failure,
        );
        expect(container.read(editor).isLoading, isFalse);
      },
    );

    test(
      'generateInstallments reloads context after a revision conflict',
      () async {
        final fresh = PaymentChangeContextFactory.makeEligible(revision: 'r8');
        when(() => lookup(original)).thenAnswer((_) async => fresh);
        when(generate).thenThrow(
          PaymentChangeResponseException(
            statusCode: 409,
            failure: PaymentChangeOperationFactory.makeFailure(
              code: PaymentChangeFailureCode.staleRevision,
            ),
          ),
        );
        await controller().generateInstallments(confirmReplacement: true);
        await container.read(provider.future);
        expect(container.read(provider).requireValue.original, same(fresh));
        expect(current().activeGroup, isNull);
        verify(generate).called(1);
      },
    );
  });
}
