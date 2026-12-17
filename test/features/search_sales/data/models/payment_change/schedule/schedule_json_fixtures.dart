const adjustmentJson = {'type': 'basisPoints', 'value': 250};
const allocationJson = {'id': 41, 'methodId': 8, 'amountCents': 2190};
const portionJson = {
  'id': 31,
  'dueDate': '2026-11-18',
  'amountCents': 4190,
  'changeCents': 0,
  'financialCreditCents': 0,
  'allocations': [allocationJson],
};
const groupJson = {
  'representation': 'nonFiscal',
  'baseDate': '2026-11-18',
  'dueCents': 4190,
  'conditionId': 5,
  'composition': '30',
  'portions': [portionJson],
};
const draftJson = {
  'discount': {'type': 'cents', 'value': 250},
  'groups': [groupJson],
};
