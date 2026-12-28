import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_context_factory.dart';
import '../context_json_fixtures.dart';

void main() {
  test('context round trips card form', () {
    final context = PaymentChangeContextFactory.makeEligible(
      replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
        groups: [PaymentChangeContextFactory.makeReplacementMethods()],
      ),
      installmentMethods: [
        PaymentChangeContextFactory.makeMethod(
          action: 'CreditCard',
          formType: 'DebitCard',
        ),
      ],
    );
    final json = PaymentChangeContextModel.fromEntity(context).toJson();
    expect(PaymentChangeContextModel.fromJson(json).toEntity(), context);
  });
  test('restricted boleto stays separate from both eligible method lists', () {
    final json = {
      'atSightConditionId': 18,
      'manualConditionId': 23,
      'restrictionDescription': 'BLOQUEIO POR ATRASO',
      'restrictedMethods': [
        {'id': 5, 'description': 'BOLETO'},
      ],
      'groups': [
        {
          'representation': 'fiscal',
          'atSightMethods': [
            {'id': 1, 'description': 'Cash'},
          ],
          'manualMethods': [
            {'id': 1, 'description': 'Cash'},
          ],
        },
      ],
    };
    final options = PaymentChangeReplacementOptionsModel.fromJson(
      json,
    ).toEntity();
    expect(options.restrictedMethods.single.id, 5);
    expect(options.restrictionDescription, 'BLOQUEIO POR ATRASO');
    expect(options.groups.single.atSightMethods.single.id, 1);
    expect(options.groups.single.manualMethods.single.id, 1);
    expect(
      PaymentChangeReplacementOptionsModel.fromEntity(options).toJson(),
      json,
    );
  });

  test('replacement options round-trip with separate representation lists', () {
    final options = PaymentChangeContextFactory.makeReplacementOptions(
      groups: [
        PaymentChangeContextFactory.makeReplacementMethods(),
        PaymentChangeContextFactory.makeReplacementMethods(
          representation: PaymentChangeRepresentation.nonFiscal,
          atSightMethods: [
            PaymentChangeContextFactory.makeReplacementMethod(19, 'Check'),
          ],
          manualMethods: [],
        ),
      ],
    );
    final entity = PaymentChangeContextFactory.makeEligible(
      replacementOptions: options,
    );
    final json = Map.of(eligibleContextJson)
      ..['replacementOptions'] = {
        'atSightConditionId': 18,
        'manualConditionId': 23,
        'groups': [
          {
            'representation': 'fiscal',
            'atSightMethods': [
              {'id': 1, 'description': 'Cash'},
              {'id': 5, 'description': 'PIX'},
            ],
            'manualMethods': [
              {'id': 5, 'description': 'PIX'},
              {'id': 67, 'description': 'Boleto'},
            ],
          },
          {
            'representation': 'nonFiscal',
            'atSightMethods': [
              {'id': 19, 'description': 'Check'},
            ],
            'manualMethods': [],
          },
        ],
      };

    expect(PaymentChangeContextModel.fromJson(json).toEntity(), entity);
    expect(PaymentChangeContextModel.fromEntity(entity).toJson(), json);
  });

  test('unavailable options round-trip in eligible and blocked contexts', () {
    for (final (context, reason) in [
      (
        eligibleContextJson,
        PaymentChangeBlockReason.unavailableAtSightCondition,
      ),
      (blockedContextJson, PaymentChangeBlockReason.missingReadSaleCondition),
    ]) {
      final json = Map.of(context)
        ..['replacementOptions'] = {'unavailableReason': reason.wireValue};
      final model = PaymentChangeContextModel.fromJson(json);
      expect(model.replacementOptions?.unavailableReason, reason);
      expect(model.replacementOptions?.groups, isEmpty);
      expect(model.toJson(), json);
      expect(
        PaymentChangeContextModel.fromEntity(model.toEntity()).toJson(),
        json,
      );
    }
  });

  test(
    'eligible contexts require options even with an at-sight legacy label',
    () {
      final json = Map.of(eligibleContextJson)
        ..remove('replacementOptions')
        ..['conditions'] = [
          {
            'id': 5,
            'description': 'À vista',
            'composition': '0',
            'internalReadSale': false,
          },
        ];
      expect(
        () => PaymentChangeContextModel.fromJson(json),
        throwsFormatException,
      );
      expect(
        () => PaymentChangeContextModel.fromJson({
          ...json,
          'replacementOptions': null,
        }),
        throwsFormatException,
      );
    },
  );

  test('available options require IDs and group fields in the response', () {
    final json = Map.of(eligibleContextJson)
      ..['replacementOptions'] = {'atSightConditionId': 18};
    expect(
      () => PaymentChangeContextModel.fromJson(json),
      throwsA(isA<TypeError>()),
    );
  });

  test('unknown replacement reasons cannot enable replacement', () {
    final json = Map.of(eligibleContextJson)
      ..['replacementOptions'] = {
        'atSightConditionId': 18,
        'manualConditionId': 23,
        'unavailableReason': 'FutureReason',
      };
    final options = PaymentChangeContextModel.fromJson(json).replacementOptions;

    expect(options?.unavailableReason, PaymentChangeBlockReason.unknown);
    expect(options?.atSightConditionId, isNull);
  });

  test('financial title restrictions preserve the Commerce block reason', () {
    const reasons = {
      'FinancialInstallmentSettled':
          PaymentChangeBlockReason.financialInstallmentSettled,
      'FinancialInstallmentBlocked':
          PaymentChangeBlockReason.financialInstallmentBlocked,
      'FinancialBankDocument': PaymentChangeBlockReason.financialBankDocument,
      'FinancialBankRemittance':
          PaymentChangeBlockReason.financialBankRemittance,
      'FinancialCovenantAssessment':
          PaymentChangeBlockReason.financialCovenantAssessment,
      'FinancialCovenantClosing':
          PaymentChangeBlockReason.financialCovenantClosing,
      'FinancialTitleRenegotiated':
          PaymentChangeBlockReason.financialTitleRenegotiated,
      'FinancialTitleVerificationFailed':
          PaymentChangeBlockReason.financialTitleVerificationFailed,
    };
    for (final entry in reasons.entries) {
      final json = Map.of(blockedContextJson)..['reason'] = entry.key;
      final context = PaymentChangeContextModel.fromJson(json).toEntity();
      expect(context.eligible, isFalse);
      expect(context.reason, entry.value);
    }
  });

  test('ERP-only payments keep the sale blocked', () {
    final json = Map.of(blockedContextJson)
      ..['reason'] = 'RequiresErpValidation';
    final context = PaymentChangeContextModel.fromJson(json);
    expect(context.eligible, isFalse);
    expect(context.reason, PaymentChangeBlockReason.requiresErpValidation);
  });

  test('eligible context round-trips using the implemented Commerce keys', () {
    final entity = PaymentChangeContextFactory.makeEligible();
    final model = PaymentChangeContextModel.fromJson(eligibleContextJson);

    expect(model.toEntity(), entity);
    expect(model.fiscalDocumentTypeDescription, 'Sales');
    expect(model.netAmountInCents, 4190);
    expect(model.toJson(), eligibleContextJson);
    expect(
      PaymentChangeContextModel.fromEntity(entity).toJson(),
      eligibleContextJson,
    );
  });

  test('omitted covenant and adjustments stay nullable', () {
    final json = Map.of(eligibleContextJson)
      ..remove('covenantId')
      ..remove('discount');
    final model = PaymentChangeContextModel.fromJson(json);

    expect(model.covenantId, isNull);
    expect(model.discount, isNull);
    expect(model.surcharge, isNull);
    expect(model.toJson(), json);
  });

  test('blocked context round-trips with identity and reason alone', () {
    final entity = PaymentChangeContextFactory.makeBlocked();
    final model = PaymentChangeContextModel.fromJson(blockedContextJson);

    expect(model.toEntity(), entity);
    expect(model.toJson(), blockedContextJson);
    expect(
      PaymentChangeContextModel.fromEntity(entity).toJson(),
      blockedContextJson,
    );
  });

  test('unknown block reasons keep the context blocked', () {
    final json = Map.of(blockedContextJson)..['reason'] = 'FutureReason';
    final model = PaymentChangeContextModel.fromJson(json);

    expect(model.eligible, isFalse);
    expect(model.reason, PaymentChangeBlockReason.unknown);
  });

  test('eligible context requires the fields needed by the editor', () {
    for (final field in const [
      'revision',
      'customer',
      'canChangeCustomer',
      'covenants',
      'fiscalDocumentTypeDescription',
      'netAmountInCents',
      'groups',
      'defaultPaymentMethods',
      'installmentPaymentMethods',
      'conditions',
    ]) {
      final json = Map.of(eligibleContextJson)..remove(field);
      expect(
        () => PaymentChangeContextModel.fromJson(json),
        throwsA(isA<TypeError>()),
        reason: 'Missing $field',
      );
    }
  });
}
