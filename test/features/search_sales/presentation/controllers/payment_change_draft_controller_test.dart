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
import 'payment_change_draft_test_controller.dart';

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
        enterprisesStateControllerProvider().overrideWith(
          () => FakeEnterprisesStateController([
            EntityFactory.makeEnterpriseEntity(
              code: 9,
            ).copyWith(CnpjNumber: '11111111111111'),
            EntityFactory.makeEnterpriseEntity(
              code: 3,
            ).copyWith(CnpjNumber: '12.345.678/0001-90'),
          ]),
        ),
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
    container.listen(draftProvider, (_, _) {});
    await container.read(provider.future);
  }

  void seedProposal(List<PaymentChangeGroupEntity> groups) =>
      (edits() as PaymentChangeDraftTestController).seedProposal(groups);

  void startGeneratedGroup() {
    edits().startPayments();
    expect(edits().applyGeneratedSchedule(current().activeGroup!), isTrue);
  }

  group('applyReceipt', () {
    ReceiptReadingEntity read(String text) => const ReceiptParser().parse(text);

    for (final debitAvailable in [false, true]) {
      test(
        'PagBank partial payment with Visa debit available = $debitAvailable',
        () async {
          const total = 1121849;
          final context = PaymentChangeContextFactory.makeEligible(
            netAmountInCents: total,
            groups: [PaymentChangeEntityFactory.makeGroup(dueCents: total)],
            installmentMethods: [
              PaymentChangeContextFactory.makeMethod(
                id: 1,
                action: 'CreditCard',
                formType: 'CreditCard',
              ),
              PaymentChangeContextFactory.makeMethod(
                id: 2,
                action: 'DebitCard',
                formType: 'DebitCard',
              ),
            ],
            replacementOptions:
                PaymentChangeContextFactory.makeReplacementOptions(
                  groups: [
                    PaymentChangeContextFactory.makeReplacementMethods(
                      atSightMethods: [
                        PaymentChangeContextFactory.makeReplacementMethod(
                          1,
                          'PAGBANK - VISA CREDITO',
                        ),
                        if (debitAvailable)
                          PaymentChangeContextFactory.makeReplacementMethod(
                            2,
                            'PAGBANK - VISA DEBITO',
                          ),
                      ],
                    ),
                  ],
                ),
          );
          await open(context);
          startGeneratedGroup();
          final receipt = read(
            'PagBank\nVIA ESTABELECIHENTO\ns590, 00\nVENDA DEBI TO yISA ELECTRON\n28/DEZ/2020',
          );
          final result = edits().applyReceipt(receipt, original: context);
          final row = current().activeGroup!.portions.single;
          expect(current().step, PaymentDraftStep.payments);
          if (debitAvailable) {
            expect(result.resolution, ReceiptResolution.partial);
            expect(row.allocations.single.methodId, 2);
            expect(row.allocations.single.amountCents, 59000);
            expect(row.remainingCents, 1062849);
          } else {
            expect(result.resolution, ReceiptResolution.noMatch);
            expect(row.allocations, isEmpty);
          }
        },
      );
    }

    const pix = r'Comprovante PIX realizado R$ 41,90 01/12/2020';
    PaymentChangeContextEntity sale({
      bool ambiguous = false,
      bool restricted = false,
    }) => PaymentChangeContextFactory.makeEligible(
      installmentMethods: [
        PaymentChangeContextFactory.makeMethod(id: 5, action: 'Pix'),
        if (ambiguous) PaymentChangeContextFactory.makeMethod(action: 'Pix'),
      ],
      replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
        groups: [PaymentChangeContextFactory.makeReplacementMethods()],
        restricted: [
          if (restricted)
            PaymentChangeContextFactory.makeReplacementMethod(5, 'Restricted'),
        ],
      ),
    );

    test(
      'Visa credit narrows suggestions without choosing the provider',
      () async {
        const names = [
          'GETNET VISA CREDITO',
          'REDE VISA CREDITO',
          'REDE MASTERCARD',
          'Cartão de Crédito',
          'VISA DEBITO',
        ];
        final context = PaymentChangeContextFactory.makeEligible(
          installmentMethods: [
            for (final (index, name) in names.indexed)
              PaymentChangeContextFactory.makeMethod(
                id: index + 1,
                action: 'CreditCard',
                formType: name.contains('DEBITO') ? 'DebitCard' : 'CreditCard',
              ),
          ],
          replacementOptions:
              PaymentChangeContextFactory.makeReplacementOptions(
                groups: [
                  PaymentChangeContextFactory.makeReplacementMethods(
                    atSightMethods: [
                      for (final (index, name) in names.indexed)
                        PaymentChangeContextFactory.makeReplacementMethod(
                          index + 1,
                          name,
                        ),
                    ],
                  ),
                ],
              ),
        );
        await open(context);
        startGeneratedGroup();
        final receipt = read(
          r'VIA CLIENTE (L) CRÉDITO À VISTA VISA ****0000 VISA CREDITO R$41,00 16/12/2020',
        );
        expect(receipt.cardBrand, ReceiptCardBrand.visa);
        final result = edits().applyReceipt(receipt, original: context);

        expect(result.resolution, ReceiptResolution.selectMethod);
        expect(
          result.candidates.map((method) => method.description),
          names.take(2),
        );
        const slip = r'VIA CLIENTE VISA CRÉDITO À VISTA R$10,00 16/12/2020';
        for (final header in ['Itaú', 'GETNET Laranjinha', 'Cielo']) {
          edits().applyReceipt(read('$header\n$slip'), original: context);
          expect(current().activeGroup!.portions.single.allocations, isEmpty);
        }
        final partial = edits().applyReceipt(
          read('GETNET\n$slip'),
          original: context,
        );
        expect(partial.resolution, ReceiptResolution.partial);
        expect(partial.remainingCents, 3190);
        final line = current().activeGroup!.portions.single.allocations.single;
        expect(line.methodId, 1);
        expect(line.amountCents, 1000);
        expect(current().step, PaymentDraftStep.payments);
      },
    );
    test('a disabled Rede method cannot allocate another provider', () async {
      final context = PaymentChangeContextFactory.makeEligible(
        installmentMethods: [
          for (final id in [1, 2])
            PaymentChangeContextFactory.makeMethod(
              id: id,
              action: 'CreditCard',
            ),
        ],
        replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
          groups: [
            PaymentChangeContextFactory.makeReplacementMethods(
              atSightMethods: [
                PaymentChangeContextFactory.makeReplacementMethod(
                  1,
                  'GETNET VISA CREDITO',
                ),
              ],
            ),
          ],
        ),
      );
      await open(context);
      startGeneratedGroup();
      final result = edits().applyReceipt(
        read(
          r'Laranjinha Itaú VIA CLIENTE VISA CRÉDITO À VISTA R$41,00 16/12/2020',
        ),
        original: context,
      );
      expect(result.resolution, ReceiptResolution.noMatch);

      expect(current().activeGroup!.portions.single.allocations, isEmpty);
    });
    test('waits for generation and replaces original only once', () async {
      final context = sale();
      await open(context);
      final receipt = read('$pix CNPJ do pagador: 11.111.111/1111-11');
      ReceiptSuggestion apply() =>
          edits().applyReceipt(receipt, original: context);
      expect(apply().resolution, ReceiptResolution.manualSchedule);
      startGeneratedGroup();
      final result = apply();
      expect(result.resolution, ReceiptResolution.readyForPreview);
      expect(result.recipientUnverified, isTrue);
      expect(result.remainingCents, 0);
      expect(apply().resolution, ReceiptResolution.manualAllocation);
      final row = current().activeGroup!.portions.single;
      expect(row.allocations.single.methodId, 5);
      expect(current().draft.discount, context.discount);
      expect(current().step, PaymentDraftStep.payments);
      expect(container.read(provider).requireValue.context, same(context));
      verify(() => lookup(original)).called(1);
      verifyNoMoreInteractions(repository);
    });

    test(
      'partial leaves a balance and preserves manual changes on retry',
      () async {
        final context = sale();
        await open(context);
        startGeneratedGroup();
        final receipt = read(pix.replaceFirst('41,90', '10,00'));
        final result = edits().applyReceipt(receipt, original: context);
        expect(result.resolution, ReceiptResolution.partial);
        expect(result.remainingCents, 3190);
        edits().updateAllocations(current().activeGroup!.portions.single, [
          PaymentChangeEntityFactory.makeAllocation(
            id: 0,
            methodId: 1,
            amountCents: 500,
          ),
        ]);
        expect(
          edits().applyReceipt(receipt, original: context).resolution,
          ReceiptResolution.manualAllocation,
        );
        expect(
          current().activeGroup!.portions.single.allocations.single.amountCents,
          500,
        );
      },
    );

    test(
      'rejects stale, invalid and mismatched receipts without edits',
      () async {
        final context = sale();
        await container.read(enterprisesStateControllerProvider().future);
        await open(context);
        startGeneratedGroup();
        final before = current();
        expect(
          edits().applyReceipt(read(pix), original: sale()).resolution,
          ReceiptResolution.staleContext,
        );
        for (final entry in {
          '$pix agendado': ReceiptResolution.invalidStatus,
          '$pix CNPJ do recebedor: 11.111.111/1111-11':
              ReceiptResolution.recipientMismatch,
          pix.replaceFirst('41,90', '41,91'): ReceiptResolution.excessiveAmount,
          'ilegível': ReceiptResolution.uncertainExtraction,
        }.entries) {
          expect(
            edits().applyReceipt(read(entry.key), original: context).resolution,
            entry.value,
          );
        }
        expect(current(), same(before));
      },
    );

    test('uses the enterprise ERP code once loaded', () async {
      final context = sale();
      await open(context);
      final receipt = read('$pix CNPJ do recebedor: 12.345.678/0001-90');
      expect(
        edits().applyReceipt(receipt, original: context).recipientUnverified,
        isTrue,
      );
      await container.read(enterprisesStateControllerProvider().future);
      startGeneratedGroup();
      final result = edits().applyReceipt(receipt, original: context);
      expect(result.recipientUnverified, isFalse);
      expect(result.resolution, ReceiptResolution.readyForPreview);
    });
    test('presents multiple candidates without allocating', () async {
      final context = sale(ambiguous: true);
      await open(context);
      startGeneratedGroup();
      final result = edits().applyReceipt(read(pix), original: context);
      expect(result.resolution, ReceiptResolution.selectMethod);
      expect(result.candidates.length, 2);
      expect(current().activeGroup!.portions.single.allocations, isEmpty);
    });

    test('restriction takes precedence over an eligible entry', () async {
      final context = sale(restricted: true);
      await open(context);
      startGeneratedGroup();
      final result = edits().applyReceipt(read(pix), original: context);
      expect(result.resolution, ReceiptResolution.restricted);
      expect(result.restrictionDescription, 'Blocked by ERP');
      expect(current().activeGroup!.portions.single.allocations, isEmpty);
    });
  });

  test('the default row cannot accept allocations before generation', () async {
    await open(PaymentChangeContextFactory.makeEligible());
    expect(current().resumablePosition, isNull);
    edits().startPayments();
    final before = current();
    expect(before.step, PaymentDraftStep.installments);
    edits().updateAllocations(before.activeGroup!.portions.single, [
      PaymentChangeEntityFactory.makeAllocation(id: 0, methodId: 1),
    ]);
    edits().editSchedule(defaultMethodId: 1);
    expect(current(), same(before));
    expect(current().schedulesReady, isFalse);
    expect(edits().applyGeneratedSchedule(before.activeGroup!), isTrue);
    expect(current().canAllocate, isTrue);
    edits().goBackTo(.installments);
    expect(current().canAllocate, isFalse);
    expect(current().schedulesReady, isFalse);
    edits().openGroup(.first);
    expect(current().canAllocate, isTrue);
    expect(current().draft, before.draft);
  });

  test(
    'eligible splits track cents independently and cancel restores the empty proposal',
    () async {
      final sale = PaymentChangeContextFactory.makeEligible(
        groups: [
          PaymentChangeEntityFactory.makeGroup(),
          PaymentChangeEntityFactory.makeGroup(
            representation: PaymentChangeRepresentation.nonFiscal,
          ),
        ],
      );
      await open(sale);
      startGeneratedGroup();
      final before = current().draft;
      final row = current().activeGroup!.portions.single;
      final cash = PaymentChangeEntityFactory.makeAllocation(
        id: 0,
        methodId: 1,
        amountCents: 1301,
      );
      final pix = PaymentChangeEntityFactory.makeAllocation(
        id: 0,
        methodId: 5,
        amountCents: row.amountCents - 1301,
      );

      edits().updateAllocations(row, [cash]);
      final partial = current().activeGroup!;
      expect(partial.paymentBalanceCents, pix.amountCents);
      expect(
        partial.portions.single.allocationBalanceCents(null),
        pix.amountCents,
      );

      final splits = [cash, pix];
      edits().updateAllocations(partial.portions.single, splits);
      splits.clear();
      expect(current().activeGroup!.portions.single.allocations, [cash, pix]);
      expect(current().activeGroup!.fullyPaid, isTrue);
      expect(current().draft.groups.last, same(before.groups.last));

      edits().cancel();
      expect(current().draft, before);
      expect(container.read(provider).requireValue.original, same(sale));
    },
  );

  test(
    'new allocations require an eligible method, zero ID and a valid amount',
    () async {
      await open(PaymentChangeContextFactory.makeEligible());
      startGeneratedGroup();
      final before = current();
      final row = before.activeGroup!.portions.single;
      for (final (id, methodId, amount) in [
        (0, 67, row.amountCents),
        (42, 1, row.amountCents),
        (0, 1, row.amountCents + 1),
        (0, 1, 0),
      ]) {
        edits().updateAllocations(row, [
          PaymentChangeEntityFactory.makeAllocation(
            id: id,
            methodId: methodId,
            amountCents: amount,
          ),
        ]);
        expect(current(), same(before));
      }
    },
  );

  for (final keepIssueDate in [true, false]) {
    test(
      'removeInstallment resolves the survivor condition with issue date $keepIssueDate',
      () async {
        final sale = PaymentChangeContextFactory.makeEligible(
          replacementOptions:
              PaymentChangeContextFactory.makeReplacementOptions(
                atSightConditionId: 51,
                manualConditionId: 52,
                groups: [PaymentChangeContextFactory.makeReplacementMethods()],
              ),
        );
        await open(sale);
        startGeneratedGroup();
        final group = current().activeGroup!;
        final issueDate = group.baseDate;
        final deferredDate = DateTime.utc(
          issueDate.year,
          issueDate.month,
          issueDate.day + 15,
        );
        edits().editInstallment(
          group.portions.single,
          dueDate: issueDate,
          amountCents: 1200,
        );
        edits().addInstallment(
          dueDate: deferredDate,
          amountCents: group.dueCents - 1200,
        );
        final chosenIndex = keepIssueDate ? 0 : 1;
        final allocation = PaymentChangeEntityFactory.makeAllocation(
          id: 0,
          methodId: 5,
          amountCents: 800,
        );
        edits().updateAllocations(
          current().activeGroup!.portions[chosenIndex],
          [allocation],
        );

        edits().removeInstallment(1 - chosenIndex);

        final remaining = current().activeGroup!;
        expect(remaining.conditionId, keepIssueDate ? 51 : 52);
        expect(
          remaining.portions.single.dueDate,
          keepIssueDate ? issueDate : deferredDate,
        );
        expect(remaining.portions.single.allocations, [allocation]);
        expect(remaining.portions.single.remainingCents, group.dueCents - 800);
        expect(container.read(provider).requireValue.original, same(sale));
        final before = current();
        edits().removeInstallment(0);
        expect(current(), same(before));
      },
    );
  }

  test(
    'removeInstallment does not transfer excess to the surviving row',
    () async {
      await open(PaymentChangeContextFactory.makeEligible());
      startGeneratedGroup();
      final first = current().activeGroup!.portions.single;
      final date = first.dueDate;
      edits().addInstallment(
        dueDate: DateTime(date.year, date.month, date.day + 15),
        amountCents: 1200,
      );
      edits().removeInstallment(1);

      expect(current().activeGroup!.portions.single, same(first));
      expect(current().activeGroup!.amountMatches, isTrue);
    },
  );

  test(
    'editInstallment switches the single row between Commerce conditions',
    () async {
      final sale = PaymentChangeContextFactory.makeEligible(
        replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
          atSightConditionId: 51,
          manualConditionId: 52,
          groups: [PaymentChangeContextFactory.makeReplacementMethods()],
        ),
      );
      await open(sale);
      startGeneratedGroup();
      final date = current().activeGroup!.baseDate;
      final later = DateTime(date.year, date.month, date.day + 15);
      final initial = current().activeGroup!.portions.single;
      final allocation = PaymentChangeEntityFactory.makeAllocation(
        id: 0,
        methodId: 5,
        amountCents: 800,
      );
      edits().updateAllocations(initial, [allocation]);
      final allocated = current().activeGroup!.portions.single;

      expect(
        edits().editInstallment(allocated, dueDate: later, amountCents: 1200),
        isNull,
      );
      final deferred = current().activeGroup!;
      expect(deferred.conditionId, 52);
      expect(
        deferred.portions.single.dueDate,
        DateTime.utc(date.year, date.month, date.day + 15),
      );
      expect(deferred.portions.single.remainingCents, 400);
      expect(deferred.portions.single.allocations, [allocation]);
      expect(deferred.dueCents, initial.amountCents);

      expect(
        edits().editInstallment(
          deferred.portions.single,
          dueDate: date,
          amountCents: initial.amountCents,
        ),
        isNull,
      );
      expect(current().activeGroup!.conditionId, 51);
      expect(current().activeGroup!.portions.single, allocated);
      expect(container.read(provider).requireValue.original, same(sale));
    },
  );

  test(
    'editInstallment preserves the draft for duplicate dates and amounts below allocations',
    () async {
      await open(PaymentChangeContextFactory.makeEligible());
      startGeneratedGroup();
      final date = current().activeGroup!.baseDate;
      final later = DateTime.utc(date.year, date.month, date.day + 15);
      edits().addInstallment(dueDate: later, amountCents: 1200);
      edits().updateAllocations(current().activeGroup!.portions.first, [
        PaymentChangeEntityFactory.makeAllocation(
          id: 0,
          methodId: 5,
          amountCents: 800,
        ),
      ]);
      final before = current();
      final row = before.activeGroup!.portions.first;

      expect(
        edits().editInstallment(row, dueDate: later, amountCents: 1200),
        PaymentChangeFailureCode.invalidInstallment,
      );
      expect(
        edits().editInstallment(row, dueDate: date, amountCents: 799),
        PaymentChangeFailureCode.invalidAllocation,
      );
      expect(current(), same(before));
    },
  );

  test(
    'addInstallment uses the Commerce manual condition and leaves the row unallocated',
    () async {
      final other = PaymentChangeEntityFactory.makeGroup(
        representation: PaymentChangeRepresentation.nonFiscal,
      );
      final sale = PaymentChangeContextFactory.makeEligible(
        groups: [PaymentChangeEntityFactory.makeGroup(), other],
        replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
          manualConditionId: 52,
        ),
      );
      await open(sale);
      startGeneratedGroup();
      final before = current().draft;
      final first = before.groups.first.portions.single;
      final date = DateTime.utc(
        first.dueDate.year,
        first.dueDate.month,
        first.dueDate.day + 15,
      );

      expect(edits().addInstallment(dueDate: date, amountCents: 1200), isNull);

      final group = current().activeGroup!;
      final added = group.portions.last;
      expect(group.conditionId, 52);
      expect(group.portions.first, same(first));
      expect(added.id, 0);
      expect(added.dueDate, date);
      expect(added.remainingCents, 1200);
      expect(added.allocations, isEmpty);
      expect(group.amountMatches, isFalse);
      expect(current().draft.groups.last, same(before.groups.last));
      expect(container.read(provider).requireValue.original, same(sale));
    },
  );

  test(
    'addInstallment rejects duplicate dates and nonpositive amounts',
    () async {
      await open(PaymentChangeContextFactory.makeEligible());
      startGeneratedGroup();
      final before = current();
      final date = before.activeGroup!.baseDate;
      final sameDay = DateTime(date.year, date.month, date.day, 14);
      final later = DateTime(date.year, date.month, date.day + 15);

      for (final (dueDate, amountCents) in [
        (sameDay, 100),
        (later, 0),
        (later, -1),
      ]) {
        expect(
          edits().addInstallment(dueDate: dueDate, amountCents: amountCents),
          PaymentChangeFailureCode.invalidInstallment,
        );
        expect(current(), same(before));
      }
    },
  );

  test('addInstallment requires a manual condition from Commerce', () async {
    await open(
      PaymentChangeContextFactory.makeEligible(
        replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
          manualConditionId: null,
        ),
      ),
    );
    startGeneratedGroup();
    final before = current();
    final date = before.activeGroup!.baseDate;
    expect(
      edits().addInstallment(
        dueDate: DateTime(date.year, date.month, date.day + 15),
        amountCents: 1200,
      ),
      PaymentChangeFailureCode.invalidCondition,
    );
    expect(current(), same(before));
  });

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
              conditionId: 23,
              dueCents: 9500,
              portions: rows,
            ),
          ],
          replacementOptions:
              PaymentChangeContextFactory.makeReplacementOptions(
                groups: [
                  PaymentChangeContextFactory.makeReplacementMethods(
                    manualMethods: [
                      PaymentChangeContextFactory.makeReplacementMethod(
                        8,
                        'Stored',
                      ),
                      PaymentChangeContextFactory.makeReplacementMethod(
                        17,
                        'New',
                      ),
                    ],
                  ),
                ],
              ),
        ),
      );
      final originalGroup = container
          .read(provider)
          .requireValue
          .original
          .groups
          .single;
      seedProposal([originalGroup]);
      edits().openGroup(.first);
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
      expect(group.conditionId, 23);
      expect(group.portions.map((p) => p.id), [1, 3]);
      expect(group.portions.first.amountCents, 8800);
      expect(group.portions.first.allocations, rows.first.allocations);
      expect(group.portions.last, rows.last);
      expect(current().totalsMatch, isFalse);
      edits().updateAllocations(current().activeGroup!.portions.first, [
        ...rows.first.allocations,
        PaymentChangeEntityFactory.makeAllocation(id: 0, amountCents: 8100),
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
    'the original multi-date at-sight schedule survives drafting and allocating new payments',
    () async {
      final rows = [
        for (final (id, day, amount) in [(31, 18, 6500), (32, 33, 3000)])
          PaymentChangeEntityFactory.makePortion(
            id: id,
            dueDate: DateTime(2026, 11, day),
            amountCents: amount,
            allocations: [
              PaymentChangeEntityFactory.makeAllocation(
                id: id,
                amountCents: amount,
              ),
            ],
          ),
      ];
      final group = PaymentChangeEntityFactory.makeGroup(
        dueCents: 9500,
        portions: rows,
      );
      final other = PaymentChangeEntityFactory.makeGroup(
        representation: PaymentChangeRepresentation.nonFiscal,
        baseDate: DateTime(2026, 12, 16),
      );
      final sale = PaymentChangeContextFactory.makeEligible(
        groups: [group, other],
        conditions: [
          PaymentChangeContextFactory.makeCondition(
            isAtSight: true,
            internalReadSale: false,
          ),
        ],
      );
      await open(sale);
      expect(current().activeGroup, isNull);
      expect(current().hasDraftChanges, isFalse);
      expect(current().draft.discount, sale.discount);
      expect(current().draft.surcharge, sale.surcharge);
      expect(current().draft.groups, hasLength(2));
      for (final (index, replacement) in current().draft.groups.indexed) {
        final source = sale.groups[index];
        expect(replacement.representation, source.representation);
        expect(replacement.baseDate, source.baseDate);
        expect(replacement.dueCents, source.dueCents);
        expect(
          replacement.conditionId,
          sale.replacementOptions!.atSightConditionId,
        );
        expect(replacement.defaultMethodId, isNull);
        expect(replacement.composition, isNull);
        final row = replacement.portions.single;
        expect(row.id, 0);
        expect(row.dueDate, source.baseDate);
        expect(row.amountCents, source.dueCents);
        expect(row.allocations, isEmpty);
        expect(row.changeCents, 0);
        expect(row.financialCreditCents, 0);
      }
      expect(container.read(provider).requireValue.original.groups, [
        group,
        other,
      ]);
      expect(sale.groups.first.portions, rows);
      startGeneratedGroup();
      expect(current().hasDraftChanges, isFalse);
      final row = current().activeGroup!.portions.single;
      edits().updateAllocations(row, [
        PaymentChangeEntityFactory.makeAllocation(
          id: 0,
          methodId: 1,
          amountCents: row.amountCents,
        ),
      ]);
      expect(current().hasDraftChanges, isTrue);
      final originalGroup = container
          .read(provider)
          .requireValue
          .original
          .groups
          .first;
      expect(originalGroup, same(group));
      expect(originalGroup.portions, rows);
    },
  );
  test(
    'customer refresh flags a retained allocation until it is corrected',
    () async {
      final sale = PaymentChangeContextFactory.makeEligible();
      await open(sale);
      startGeneratedGroup();
      final row = current().activeGroup!.portions.single;
      final allocation = PaymentChangeEntityFactory.makeAllocation(
        id: 0,
        methodId: 1,
        amountCents: row.amountCents,
      );
      edits().updateAllocations(row, [allocation]);
      final proposal = current().draft;
      expect(
        container
            .read(provider)
            .requireValue
            .hasIneligibleAllocations(proposal.groups.single),
        isFalse,
      );
      edits().openGroup(null);

      final selected = PaymentChangeOperationFactory.makeCustomerSelection(
        customerId: 11,
      );
      when(() => lookup(selected)).thenAnswer(
        (_) async => PaymentChangeContextFactory.makeEligible(
          customerId: 11,
          covenantId: null,
          replacementOptions:
              PaymentChangeContextFactory.makeReplacementOptions(
                groups: [
                  PaymentChangeContextFactory.makeReplacementMethods(
                    atSightMethods: [
                      PaymentChangeContextFactory.makeReplacementMethod(
                        5,
                        'PIX',
                      ),
                    ],
                    manualMethods: [
                      PaymentChangeContextFactory.makeReplacementMethod(
                        1,
                        'Cash',
                      ),
                    ],
                  ),
                ],
              ),
        ),
      );
      await container.read(provider.notifier).selectCustomer(11);
      edits().startPayments();

      final session = container.read(provider).requireValue;
      expect(session.original, same(sale));
      expect(current().draft, same(proposal));
      expect(session.hasIneligibleAllocations(current().activeGroup!), isTrue);
      expect(current().generatedGroups, isEmpty);
      expect(edits().applyGeneratedSchedule(current().activeGroup!), isTrue);

      edits().updateAllocations(current().activeGroup!.portions.single, [
        PaymentChangeEntityFactory.makeAllocation(
          id: 0,
          methodId: 5,
          amountCents: row.amountCents,
        ),
      ]);
      expect(session.hasIneligibleAllocations(current().activeGroup!), isFalse);
    },
  );
  test(
    'an eligible customer can start a draft when the original had no methods',
    () async {
      final sale = PaymentChangeContextFactory.makeEligible(
        replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
          atSightConditionId: null,
          manualConditionId: null,
          unavailableReason:
              PaymentChangeBlockReason.noEligibleReplacementMethods,
        ),
      );
      await open(sale);
      edits().startPayments();
      expect(container.read(draftProvider), isNull);
      final selected = PaymentChangeOperationFactory.makeCustomerSelection(
        customerId: 11,
      );
      when(() => lookup(selected)).thenAnswer(
        (_) async => PaymentChangeContextFactory.makeEligible(
          customerId: 11,
          covenantId: null,
        ),
      );
      await container.read(provider.notifier).selectCustomer(11);
      edits().startPayments();

      expect(current().activeGroup!.dueCents, sale.groups.single.dueCents);
      expect(current().activeGroup!.portions.single.allocations, isEmpty);
      expect(current().hasDraftChanges, isFalse);
    },
  );

  test(
    'startPayments leaves allocations empty after selecting a covenant',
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
      expect(current().activePosition, PaymentGroupPosition.first);
      expect(current().activeGroup!.portions.single.allocations, isEmpty);
    },
  );
  Future<void> openSchedule(PaymentChangeGroupEntity group) async {
    await open(PaymentChangeContextFactory.makeEligible(groups: [group]));
    seedProposal([group]);
    edits().openGroup(.first);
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
      seedProposal([fiscal, other]);
      edits().openGroup(.first);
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
        edits().openGroup(.second);
        edits().editSchedule(defaultMethodId: 7);
        edits().updateDiscountOrSurcharge(
          discount: PaymentChangeEntityFactory.makeAdjustment(value: 123),
        );
        final before = current();
        edits().openGroup(null);
        expect(current().activePosition, isNull);
        expect(current().draft, same(before.draft));
        expect(
          current().groupsNeedingRecalculation,
          before.groupsNeedingRecalculation,
        );
        edits().openGroup(.first);
        expect(current().activeGroup!.defaultMethodId, 6);
        edits().openGroup(.second);
        expect(current().activeGroup!.defaultMethodId, 7);
      },
    );
    test(
      'applyDueAmounts ignores incomplete totals and keeps manual edits',
      () {
        edits().editSchedule(defaultMethodId: 4);
        edits().updateDiscountOrSurcharge(removeDiscount: true);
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
      expect(
        current().draft.groups.every(
          (g) => g.portions.single.allocations.isEmpty,
        ),
        isTrue,
      );
    });
    test('build resets the draft after a revision change', () async {
      edits().editSchedule(defaultMethodId: 7);
      final fresh = PaymentChangeContextFactory.makeEligible(revision: 'r8');
      when(() => lookup(original)).thenAnswer((_) async => fresh);
      await container.refresh(provider.future);
      expect(current().activeGroup, isNull);
      expect(
        current().draft.groups.single.portions.single.allocations,
        isEmpty,
      );
    });
    test('applyGeneratedSchedule tracks identical schedules per group', () {
      edits().cancel();
      edits().startPayments();
      final before = current();
      expect(before.generatedGroups, isEmpty);
      expect(before.step, PaymentDraftStep.installments);
      expect(edits().applyGeneratedSchedule(other), isFalse);
      expect(current(), before);
      expect(edits().applyGeneratedSchedule(before.activeGroup!), isTrue);
      expect(current(), isNot(before));
      expect(current().draft, before.draft);
      expect(current().generatedGroups, {fiscal.representation});
      expect(() => current().generatedGroups.clear(), throwsUnsupportedError);
      edits().updateReviewInput(password: '123');
      edits().openGroup(null);
      expect(current().step, PaymentDraftStep.customer);
      edits().openGroup(.second);
      expect(current().generatedGroups, {fiscal.representation});
      expect(current().canAllocate, isFalse);
      expect(edits().applyGeneratedSchedule(current().activeGroup!), isTrue);
      expect(current().generatedGroups, {
        fiscal.representation,
        other.representation,
      });
    });

    test('openGroup selects the schedule in Commerce order', () {
      expect(current().activeGroup, same(fiscal));
      edits().openGroup(.second);
      expect(current().activeGroup, same(other));
    });

    test(
      'openGroup preserves edits when returning to the previous group and customer',
      () {
        edits().openGroup(.second);
        edits().editSchedule(defaultMethodId: 7);
        edits().openGroup(.first);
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
        edits().openGroup(.second);
        expect(current().activeDueCents, isNull);
      },
    );
  });
}
