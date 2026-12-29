import 'dart:async';

import 'package:celta_inventario/core/presentation/controllers/enterprises/enterprises.dart';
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

import '../../../../mocks/mocks.dart';
import '../../data/sale_movement_test_factory.dart';
import '../../domain/entities/payment_change/payment_change_context_factory.dart';
import '../../domain/entities/payment_change/payment_change_entity_factory.dart';
import '../../domain/entities/payment_change/payment_change_operation_factory.dart';

class _Repository extends Mock implements IEcPaymentChangeRepository {}

void main() {
  final params = SaleMovementTestFactory.makeRequestParams();
  final original = PaymentChangeOperationFactory.makeOriginalSelection();
  final context = PaymentChangeContextFactory.makeEligible(
    installmentMethods: [
      PaymentChangeContextFactory.makeMethod(id: 5, action: 'Pix'),
    ],
  );
  final query = SaleMovementTestFactory.makeDetailsQuery(movementId: 701);
  final generation = PaymentChangeOperationFactory.makeGeneration(
    conditionId: 18,
    covenantId: 9,
    discount: context.discount,
    replacementSchedule: PaymentChangeOperationFactory.makeReplacementSchedule(
      firstDueDate: context.groups.single.baseDate,
    ),
  );
  final group = PaymentChangeEntityFactory.makeGroup(
    conditionId: 18,
    portions: [PaymentChangeEntityFactory.makePortion(allocations: [])],
  );
  final proposal = PaymentChangeEntityFactory.makeDraft(
    groups: [
      PaymentChangeEntityFactory.makeGroup(
        conditionId: 18,
        portions: [
          PaymentChangeEntityFactory.makePortion(
            allocations: [
              PaymentChangeEntityFactory.makeAllocation(
                id: 0,
                methodId: 5,
                amountCents: 4190,
                methodDescription: 'PIX',
              ),
            ],
          ),
        ],
      ),
    ],
  );
  final preview = PaymentChangeOperationFactory.makeSave(draft: proposal);
  late _Repository repository;
  late ProviderContainer container;
  final draft = paymentChangeDraftControllerProvider;
  const pix = r'Comprovante PIX realizado R$ 41,90 01/12/2020';
  PaymentReceiptInput input(String text) => PaymentReceiptInput(
    query,
    'receipt.jpg',
    const ReceiptParser().parse(text),
  );

  setUp(() {
    repository = _Repository();
    when(
      () => repository.getPaymentChangeContext(params, original),
    ).thenAnswer((_) async => context);
    when(
      () => repository.generatePaymentInstallments(params, generation),
    ).thenAnswer((_) async => group);
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        paymentChangeArgsProvider.overrideWithValue((
          enterpriseId: 3,
          movementId: 701,
        )),
        ecRequestParamsProvider().overrideWith((ref) async => params),
        ecPaymentChangeRepositoryProvider.overrideWithValue(repository),
        enterprisesStateControllerProvider().overrideWith(
          () => FakeEnterprisesStateController([]),
        ),
      ],
    );
    container.listen(paymentChangeContextControllerProvider, (_, _) {});
    container.listen(draft, (_, _) {});
    container.listen(paymentChangeEditorControllerProvider, (_, _) {});
    container.listen(paymentChangePreviewControllerProvider, (_, _) {});
    container.listen(paymentChangeSaveControllerProvider, (_, _) {});
  });

  test(
    'prepares review once with original customer and covenant without saving',
    () async {
      when(
        () => repository.previewPayments(params, preview),
      ).thenAnswer((_) async => proposal);
      final provider = receiptSuggestionControllerProvider(
        input('$pix Pagador: Outra Pessoa'),
      );
      container.listen(provider, (_, _) {});
      final result = await container.read(provider.future);
      expect(result?.resolution, ReceiptResolution.readyForPreview);
      expect(await container.read(provider.future), same(result));
      expect(container.read(draft)!.step, PaymentDraftStep.review);
      verify(
        () => repository.getPaymentChangeContext(params, original),
      ).called(1);
      verify(
        () => repository.generatePaymentInstallments(params, generation),
      ).called(1);
      verify(() => repository.previewPayments(params, preview)).called(1);
      verifyNoMoreInteractions(repository);
    },
  );

  test(
    'partial receipt leaves the remaining amount open for editing',
    () async {
      final provider = receiptSuggestionControllerProvider(
        input(pix.replaceFirst('41,90', '10,00')),
      );
      container.listen(provider, (_, _) {});
      expect((await container.read(provider.future))?.remainingCents, 3190);
      expect(container.read(draft)!.step, PaymentDraftStep.payments);
      expect(
        container.read(paymentChangePreviewControllerProvider).value,
        isNull,
      );
    },
  );

  test('card installments require manual scheduling', () async {
    final provider = receiptSuggestionControllerProvider(
      input(r'Via cliente crédito 3x R$ 41,90 01/12/2020'),
    );
    container.listen(provider, (_, _) {});
    expect(
      (await container.read(provider.future))?.resolution,
      ReceiptResolution.manualSchedule,
    );
    expect(container.read(draft)!.step, PaymentDraftStep.installments);
    verify(
      () => repository.getPaymentChangeContext(params, original),
    ).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('preview failure restores the draft and retry allocates once', () async {
    when(
      () => repository.previewPayments(params, preview),
    ).thenThrow(PaymentChangeFailureCode.invalidResponse);
    final provider = receiptSuggestionControllerProvider(input(pix));
    container.listen(provider, (_, _) {});
    await expectLater(
      container.read(provider.future),
      throwsA(PaymentChangeFailureCode.invalidResponse),
    );
    expect(container.read(draft)!.hasDraftChanges, isFalse);
    expect(container.read(draft)!.step, PaymentDraftStep.customer);
    when(
      () => repository.previewPayments(params, preview),
    ).thenAnswer((_) async => proposal);
    container.invalidate(provider);
    await container.read(provider.future);
    expect(container.read(draft)!.draft, proposal);
  });

  test('late generation cannot overwrite an operator edit', () async {
    final started = Completer<void>();
    final pending = Completer<PaymentChangeGroupEntity>();
    when(
      () => repository.generatePaymentInstallments(params, generation),
    ).thenAnswer((_) {
      started.complete();
      return pending.future;
    });
    final provider = receiptSuggestionControllerProvider(input(pix));
    container.listen(provider, (_, _) {});
    await started.future;
    container.read(draft.notifier).goBackTo(.customer);
    final edited = container.read(draft);
    pending.complete(group);
    expect(await container.read(provider.future), isNull);
    expect(container.read(draft), same(edited));
  });

  test(
    'a stale revision reloads the original sale without reapplying',
    () async {
      when(
        () => repository.generatePaymentInstallments(params, generation),
      ).thenThrow(PaymentChangeFailureCode.staleRevision);
      final provider = receiptSuggestionControllerProvider(input(pix));
      container.listen(provider, (_, _) {});
      expect(
        (await container.read(provider.future))?.resolution,
        ReceiptResolution.staleContext,
      );
      await container.read(paymentChangeContextControllerProvider.future);
      expect(container.read(draft)!.step, PaymentDraftStep.customer);
      verify(
        () => repository.getPaymentChangeContext(params, original),
      ).called(2);
      verify(
        () => repository.generatePaymentInstallments(params, generation),
      ).called(1);
      verifyNoMoreInteractions(repository);
    },
  );

  test('a blocked customer stays on Customer without generation', () async {
    when(
      () => repository.getPaymentChangeContext(params, original),
    ).thenAnswer((_) async => PaymentChangeContextFactory.makeBlocked());
    container.invalidate(paymentChangeContextControllerProvider);
    final provider = receiptSuggestionControllerProvider(input(pix));
    container.listen(provider, (_, _) {});
    expect(await container.read(provider.future), isNull);
    expect(container.read(draft), isNull);
    verifyNever(
      () => repository.generatePaymentInstallments(params, generation),
    );
  });

  for (final failSecond in [false, true]) {
    test(
      'generates both groups and ${failSecond ? "rolls back a failure" : "leaves allocation to the operator"}',
      () async {
        final groups = [
          PaymentChangeEntityFactory.makeGroup(dueCents: 2000),
          PaymentChangeEntityFactory.makeGroup(
            representation: PaymentChangeRepresentation.nonFiscal,
            dueCents: 2190,
          ),
        ];
        final split = PaymentChangeContextFactory.makeEligible(
          groups: groups,
          installmentMethods: context.installmentPaymentMethods,
        );
        when(
          () => repository.getPaymentChangeContext(params, original),
        ).thenAnswer((_) async => split);
        container.invalidate(paymentChangeContextControllerProvider);
        for (final item in groups) {
          final request = PaymentChangeOperationFactory.makeGeneration(
            conditionId: 18,
            covenantId: 9,
            discount: split.discount,
            representation: item.representation,
            replacementSchedule: generation.replacementSchedule,
          );
          when(
            () => repository.generatePaymentInstallments(params, request),
          ).thenAnswer((_) async {
            if (failSecond && item == groups.last) {
              throw PaymentChangeFailureCode.invalidResponse;
            }
            return PaymentChangeEntityFactory.makeGroup(
              conditionId: 18,
              representation: item.representation,
              dueCents: item.dueCents,
              portions: [
                PaymentChangeEntityFactory.makePortion(
                  amountCents: item.dueCents,
                  allocations: [],
                ),
              ],
            );
          });
        }
        final provider = receiptSuggestionControllerProvider(input(pix));
        container.listen(provider, (_, _) {});
        if (failSecond) {
          await expectLater(
            container.read(provider.future),
            throwsA(PaymentChangeFailureCode.invalidResponse),
          );
          expect(container.read(draft)!.generatedGroups, isEmpty);
          expect(container.read(draft)!.hasDraftChanges, isFalse);
          expect(container.read(draft)!.step, PaymentDraftStep.customer);
        } else {
          expect(
            (await container.read(provider.future))?.resolution,
            ReceiptResolution.manualAllocation,
          );
          expect(container.read(draft)!.generatedGroups, hasLength(2));
          expect(container.read(draft)!.step, PaymentDraftStep.payments);
          expect(
            container
                .read(draft)!
                .draft
                .groups
                .every((g) => g.portions.single.allocations.isEmpty),
            isTrue,
          );
        }
      },
    );
  }

  test(
    'disposing a receipt ignores late generation in a live payment flow',
    () async {
      final started = Completer<void>();
      final pending = Completer<PaymentChangeGroupEntity>();
      when(
        () => repository.generatePaymentInstallments(params, generation),
      ).thenAnswer((_) {
        started.complete();
        return pending.future;
      });
      final provider = receiptSuggestionControllerProvider(input(pix));
      final subscription = container.listen(provider, (_, _) {});
      await started.future;
      subscription.close();
      await container.pump();
      expect(container.exists(provider), isFalse);
      pending.complete(group);
      await container.pump();
      expect(container.read(draft)!.generatedGroups, isEmpty);
      expect(
        container.read(paymentChangeEditorControllerProvider).isLoading,
        isFalse,
      );
      verifyNever(() => repository.previewPayments(params, preview));
    },
  );

  for (final entry in {
    'scheduled': ('$pix agendado', ReceiptResolution.invalidStatus),
    'pending': ('$pix pendente', ReceiptResolution.invalidStatus),
    'cancelled': ('$pix cancelado', ReceiptResolution.invalidStatus),
    'reversed': ('$pix estornado', ReceiptResolution.invalidStatus),
    'unreadable': ('ilegível', ReceiptResolution.uncertainExtraction),
    'missing amount': (
      'Comprovante PIX realizado 01/12/2020',
      ReceiptResolution.uncertainExtraction,
    ),
    'excess': (
      pix.replaceFirst('41,90', '41,91'),
      ReceiptResolution.excessiveAmount,
    ),
    'unsupported currency': (
      pix.replaceFirst(r'R$', 'USD'),
      ReceiptResolution.uncertainExtraction,
    ),
  }.entries) {
    test('stops ${entry.key} before installment generation', () async {
      final (text, reason) = entry.value;
      final provider = receiptSuggestionControllerProvider(input(text));
      container.listen(provider, (_, _) {});
      expect((await container.read(provider.future))?.resolution, reason);
      expect(container.read(draft)!.step, PaymentDraftStep.customer);
      expect(container.read(draft)!.hasDraftChanges, isFalse);
      verify(
        () => repository.getPaymentChangeContext(params, original),
      ).called(1);
      verifyNoMoreInteractions(repository);
    });
  }

  test(
    'transfer requires a manual choice and leaves all money unallocated',
    () async {
      final provider = receiptSuggestionControllerProvider(
        input(pix.replaceFirst('PIX', 'TED')),
      );
      container.listen(provider, (_, _) {});
      final result = await container.read(provider.future);
      expect(result?.resolution, ReceiptResolution.noMatch);
      final state = container.read(draft)!;
      expect(state.step, PaymentDraftStep.payments);
      expect(state.activeGroup!.portions.single.allocations, isEmpty);
      verifyNever(() => repository.previewPayments(params, preview));
    },
  );

  test('another movement cannot reuse a receipt', () async {
    final provider = receiptSuggestionControllerProvider(
      PaymentReceiptInput(
        SaleMovementTestFactory.makeDetailsQuery(movementId: 702),
        'other.jpg',
        input(pix).reading,
      ),
    );
    container.listen(provider, (_, _) {});
    expect(await container.read(provider.future), isNull);
    expect(container.read(draft)!.hasDraftChanges, isFalse);
    verifyNever(
      () => repository.generatePaymentInstallments(params, generation),
    );
  });
  for (final (method, receipt) in [
    (
      'REDE VISA CREDITO',
      r'Laranjinha Itaú VIA CLIENTE VISA CRÉDITO À VISTA R$41,90 16/12/2020',
    ),
    (
      'PAGBANK VISA CREDITO',
      'PagBank\nVIA ESTABELEC IMENTO\nVENDA CREDITO VISA\nR41,90\n16/12/2020',
    ),
  ]) {
    test(
      '$method generates one installment, previews once and allows stepping back',
      () async {
        final sale = PaymentChangeContextFactory.makeEligible(
          installmentMethods: [
            for (final id in [1, 5])
              PaymentChangeContextFactory.makeMethod(
                id: id,
                action: 'CreditCard',
                formType: 'CreditCard',
              ),
          ],
          replacementOptions:
              PaymentChangeContextFactory.makeReplacementOptions(
                groups: [
                  PaymentChangeContextFactory.makeReplacementMethods(
                    atSightMethods: [
                      PaymentChangeContextFactory.makeReplacementMethod(
                        1,
                        'GETNET VISA CREDITO',
                      ),
                      PaymentChangeContextFactory.makeReplacementMethod(
                        5,
                        method,
                      ),
                    ],
                  ),
                ],
              ),
        );
        final expected = PaymentChangeEntityFactory.makeDraft(
          groups: [
            PaymentChangeEntityFactory.makeGroup(
              conditionId: 18,
              portions: [
                PaymentChangeEntityFactory.makePortion(
                  allocations: [
                    PaymentChangeEntityFactory.makeAllocation(
                      id: 0,
                      methodId: 5,
                      amountCents: 4190,
                      methodDescription: method,
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
        final request = PaymentChangeOperationFactory.makeSave(draft: expected);
        when(
          () => repository.getPaymentChangeContext(params, original),
        ).thenAnswer((_) async => sale);
        container.invalidate(paymentChangeContextControllerProvider);
        when(
          () => repository.previewPayments(params, request),
        ).thenAnswer((_) async => expected);
        final provider = receiptSuggestionControllerProvider(input(receipt));
        container.listen(provider, (_, _) {});
        await container.read(provider.future);
        expect(container.read(draft)!.step, PaymentDraftStep.review);
        expect(container.read(draft)!.draft, expected);
        verify(
          () => repository.generatePaymentInstallments(params, generation),
        ).called(1);
        container.read(draft.notifier).goBackTo(.payments);
        await container.pump();
        expect(container.read(draft)!.step, PaymentDraftStep.payments);
        expect(container.read(draft)!.draft, expected);
        verify(() => repository.previewPayments(params, request)).called(1);
        verifyNever(() => repository.changePayments(params, request));
      },
    );
  }
}
