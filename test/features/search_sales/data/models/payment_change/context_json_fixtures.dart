import 'schedule/schedule_json_fixtures.dart';

const customerJson = {'id': 10, 'name': 'Customer'};
const installmentLimitJson = {'aboveCents': 2000, 'maximum': 3};
const covenantJson = {
  'id': 9,
  'name': 'Covenant',
  'installmentLimits': [installmentLimitJson],
};
const methodJson = {'id': 1, 'description': 'Payment method', 'action': 'Cash'};
const conditionJson = {
  'id': 5,
  'description': 'Condition',
  'composition': '30',
  'internalReadSale': true,
};

const eligibleContextJson = {
  'enterpriseId': 3,
  'movementId': 701,
  'eligible': true,
  'revision': 'r7',
  'customer': customerJson,
  'canChangeCustomer': true,
  'covenantId': 9,
  'covenants': [covenantJson],
  'fiscalDocumentTypeDescription': 'Sales',
  'netAmountInCents': 4190,
  'discount': {'type': 'cents', 'value': 250},
  'groups': [
    {
      'representation': 'fiscal',
      'baseDate': '2026-11-18',
      'dueCents': 4190,
      'conditionId': 5,
      'composition': '30',
      'portions': [portionJson],
    },
  ],
  'defaultPaymentMethods': [methodJson],
  'installmentPaymentMethods': [
    methodJson,
    {'id': 1, 'description': 'Payment method', 'action': 'Check'},
  ],
  'conditions': [conditionJson],
  'replacementOptions': {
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
    ],
  },
};

const blockedContextJson = {
  'enterpriseId': 3,
  'movementId': 701,
  'eligible': false,
  'reason': 'SaleCancelled',
};
