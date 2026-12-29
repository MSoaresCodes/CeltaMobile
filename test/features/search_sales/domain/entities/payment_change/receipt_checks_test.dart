import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import 'payment_change_context_factory.dart';

void main() {
  const parser = ReceiptParser();
  const make = PaymentChangeContextFactory.makeMethod;

  const merchantCopy = '''(O PagBank
28/DEZ/2026 17:19
******1234
VIA ESTABELECIHENTO
AUTO:123456
s590, 00
VENDA DEBI TO yISA ELECTRON
AUTORIZADO0 COH SENHA
CNPJ: 12. 345. 678/o001-95
CV:123456
PLABEL: DEBITO''';

  test('reads a noisy PagBank merchant copy', () {
    final reading = parser.parse(merchantCopy);
    expect(reading.documentType, ReceiptDocument.terminalReceipt);
    expect(reading.transactionStatus, ReceiptStatus.completed);
    expect(reading.paymentType, ReceiptMethod.debitCard);
    expect(reading.cardBrand, ReceiptCardBrand.visa);
    expect(reading.acquirer, ReceiptAcquirer.pagBank);
    expect(reading.paymentDate, '2026-12-28');
    expect(reading.amountCents, 59000);
    expect(reading.recipientCnpj, '12345678000195');
    expect(
      reading.issuesFor(
        today: DateTime(2026, 12, 28),
        enterpriseCnpj: '12.345.678/0001-95',
        netCents: 59000,
      ),
      isEmpty,
    );
  });

  test('keeps rejection and ambiguity checks for noisy merchant copies', () {
    expect(
      parser.parse('$merchantCopy\nNEGADA').transactionStatus,
      ReceiptStatus.cancelled,
    );
    expect(parser.parse('$merchantCopy\nR\$10,00').amountCents, isNull);
    expect(parser.parse('COMPROVANTE PIX\ns590, 00').amountCents, isNull);
    expect(
      parser.parse(merchantCopy.replaceFirst('s590', 'NSU: s590')).amountCents,
      isNull,
    );
  });

  test('matches POS identifiers to ERP descriptions while preserving Visa', () {
    const examples = {
      'Laranjinha Itaú': 'REDE',
      'Getnet': 'GETNET',
      'Cielo': 'CIELO',
      'StoneID: 123': 'STONE',
      'Moderninha': 'PAGSEGURO',
      'Minizinha NFC': 'PAGBANK',
      'Mercado Pago': 'MERCADOPAGO',
      'Point Smart 2': 'MERCADO PAGO',
      'Point Pro 3': 'MERCADO PAGO',
      'SumUp Solo': 'SUM UP',
      'Safra Pay': 'SAFRAPAY',
      'InfinitePay': 'INFINITE PAY',
      'Sipag': 'SIPAG',
      'Banrisul Vero': 'VERO',
      'Azulzinha da Caixa': 'AZULZINHA',
      'Ton T3 Smart': 'TON',
      'Bin Smart': 'BIN',
      'Máquina de Cartões Sicredi': 'SICREDI',
      'PicPay PJ': 'PICPAY',
    };
    final detected = <ReceiptAcquirer>{};
    for (final entry in examples.entries) {
      final reading = parser.parse(
        '${entry.key}\nVIA CLIENTE VISA CRÉDITO À VISTA',
      );
      expect(reading.cardBrand, ReceiptCardBrand.visa, reason: entry.key);
      expect(
        reading.acquirer?.matchesMethod('${entry.value} VISA CREDITO'),
        isTrue,
        reason: entry.key,
      );
      detected.add(reading.acquirer!);
    }
    expect(detected, unorderedEquals(ReceiptAcquirer.values));
  });

  test('avoids ambiguous providers, bank names and unrelated identifiers', () {
    for (final text in [
      'BIN: 123456',
      'Emissor Sicredi',
      'Itaú Santander Safra Caixa Banrisul',
      'Point 123',
      'Cartão PicPay',
      'Moderninha Cielo',
      'VeroCard',
    ]) {
      expect(ReceiptAcquirer.detect(text), isNull, reason: text);
    }
  });

  test('recognizes every SiTef 2.59 brand by name', () {
    const brands = ReceiptCardBrand.values;
    expect(brands, hasLength(464));
    for (final brand in brands) {
      expect(
        ReceiptCardBrand.detect(brand.sitefName),
        brand,
        reason: brand.sitefName,
      );
      expect(
        parser
            .parse('Via cliente credito Bandeira: ${brand.sitefName}')
            .cardBrand,
        brand,
        reason: brand.sitefName,
      );
    }
  });

  test('normalizes spacing and keeps aliases on the matching brand', () {
    const detect = ReceiptCardBrand.detect;
    expect(detect('AmericanExpress'), ReceiptCardBrand.amex);
    expect(detect('Hiper   Card'), ReceiptCardBrand.hipercard);
    expect(detect('Diners Club'), ReceiptCardBrand.diners);
    expect(detect('Bradescard Master'), ReceiptCardBrand.bradescardMastercard);
    expect(detect('Midway Master Card'), ReceiptCardBrand.midwayMastercard);
    expect(detect('PãodeAçúcar'), ReceiptCardBrand.paoDeAcucar);
  });

  test('uses provider names as fallback and guards ordinary receipt words', () {
    const detect = ReceiptCardBrand.detect;
    expect(detect('GETNET CREDITO'), ReceiptCardBrand.getnet);
    expect(detect('GETNET CIELO CREDITO'), isNull);
    expect(detect('TOTAL 41,00'), isNull);
    expect(detect('Bandeira: TOTAL 41,00'), ReceiptCardBrand.total);
    expect(detect('GETNET VISA ELO'), isNull);
  });

  test(
    'distinguishes compound brands, providers, codes and receipt metadata',
    () {
      const detect = ReceiptCardBrand.detect;
      expect(
        detect('Itau GETNET VISA CREDITO TOTAL 41,00'),
        ReceiptCardBrand.visa,
      );
      expect(detect('BRADESCARD VISA'), ReceiptCardBrand.bradescardVisa);
      expect(detect('Midway Mastercard'), ReceiptCardBrand.midwayMastercard);
      expect(detect('Pão de Açúcar'), ReceiptCardBrand.paoDeAcucar);
      expect(detect('Bandeira SiTef: 00001'), isNull);
      expect(detect('Bandeira SiTef: 00001 ELO'), ReceiptCardBrand.elo);
      expect(detect('NSU 00001 TOTAL 41,00 15 MAR 2025'), isNull);
      expect(detect('Crédito à vista'), isNull);
      expect(detect('Crédito Visa Elo'), isNull);
    },
  );
  test(
    'detects a single card brand and preserves it through date correction',
    () {
      for (final entry in {
        'VISA VISA DEBITO': ReceiptCardBrand.visa,
        'Master Card': ReceiptCardBrand.mastercard,
        'ELO': ReceiptCardBrand.elo,
        'HIPERCARD': ReceiptCardBrand.hipercard,
        'AMEX': ReceiptCardBrand.amex,
        'American Express': ReceiptCardBrand.amex,
      }.entries) {
        final receipt = parser.parse('Via cliente débito ${entry.key}');
        expect(receipt.withPaymentDate(DateTime(2026)).cardBrand, entry.value);
      }
      expect(parser.parse('PIX enviado Visa').cardBrand, isNull);
      expect(parser.parse('Débito VISA ELO').cardBrand, isNull);
      expect(parser.parse('Crédito AVISAR').cardBrand, isNull);
    },
  );
  test('keeps a misread month for correction before comparing the sale', () {
    final reading = parser.parse(
      'CREDITO A VISTA\n19/18/2026 17H32\nRS122,67\nVIA CLIENTE (L)',
    );
    expect(reading.paymentDate, isNull);
    expect(reading.invalidPaymentDate, '19/18/2026');
    final corrected = reading.withPaymentDate(DateTime(2026, 10, 19));
    expect(corrected.invalidPaymentDate, isNull);
    expect(corrected.paymentDate, '2026-10-19');
    expect(corrected.amountCents, 12267);
    expect(
      corrected.issuesFor(
        today: DateTime(2027),
        saleDate: DateTime(2026, 10, 20),
        netCents: 12267,
      ),
      unorderedEquals([
        ReceiptIssue.differentDate,
        ReceiptIssue.recipientUnverified,
      ]),
    );
  });

  test('reads the date beside the terminal clock despite OCR spacing', () {
    for (final timestamp in [
      '19/10/2026 17H52',
      '19/10/202617H52',
      '19/1O/2O26 17 H 52',
    ]) {
      expect(
        parser.parse(timestamp).paymentDate,
        '2026-10-19',
        reason: timestamp,
      );
    }
    expect(parser.parse('31/02/202617H52').paymentDate, isNull);
    expect(parser.parse('19/10/2026123456').paymentDate, isNull);
  });

  test('printed card copy needs no approval text or authorization code', () {
    const slip =
        'VIA CLIENTE (L)\n19/10/2026 17H32\nREF 17.10 2026\n'
        'CRÉDITO À VISTA R\$122,67\nVISA CREDITO\nCNPJ:12.345.678/0001-90';
    final reading = parser.parse(slip);
    expect(reading.amountCents, 12267);
    expect(reading.paymentDate, '2026-10-19');
    expect(reading.recipientCnpj, '12345678000190');
    expect(reading.transactionStatus, ReceiptStatus.completed);
    expect(
      reading.issuesFor(
        today: DateTime(2027),
        saleDate: DateTime(2026, 10, 20),
        netCents: 10000,
        enterpriseCnpj: '11111111111111',
      ),
      unorderedEquals([
        ReceiptIssue.recipientMismatch,
        ReceiptIssue.differentDate,
        ReceiptIssue.excessiveAmount,
      ]),
    );
    expect(
      parser.parse('$slip AUTO:123456 CANCELAMENTO').transactionStatus,
      ReceiptStatus.cancelled,
    );
    expect(
      parser.parse('VIA CLIENTE DÉBITO').transactionStatus,
      ReceiptStatus.completed,
    );
    expect(
      parser.parse('Comprovante PIX').transactionStatus,
      ReceiptStatus.unknown,
    );
    expect(parser.parse('$slip CNPJ:11.111.111/1111-11').recipientCnpj, isNull);
  });

  test('reports every mismatch, even when the status is unknown', () {
    final reading = parser.parse(
      r'Comprovante PIX R$ 62,50 05/02/2025 CNPJ do recebedor: 12.345.678/0001-90',
    );
    expect(
      reading.issuesFor(
        today: DateTime(2026),
        saleDate: DateTime(2025, 2),
        netCents: 4190,
        enterpriseCnpj: '98765432000100',
      ),
      unorderedEquals([
        ReceiptIssue.recipientMismatch,
        ReceiptIssue.unknownStatus,
        ReceiptIssue.differentDate,
        ReceiptIssue.excessiveAmount,
      ]),
    );
  });

  test('a partial payment proceeds without a warning', () {
    final reading = parser.parse(merchantCopy);
    expect(
      reading.issuesFor(
        today: DateTime(2026, 12, 28),
        saleDate: DateTime(2026, 12, 28),
        netCents: 1121849,
        enterpriseCnpj: '12345678000195',
      ),
      isEmpty,
    );
  });

  test('a partial payment still reports other warnings', () {
    final reading = parser.parse(r'Comprovante PIX enviado R$ 10,00 5-2-2025');
    final issues = reading.issuesFor(
      today: DateTime(2026),
      saleDate: DateTime(2025, 2, 6),
      netCents: 4190,
    );
    expect(
      issues,
      unorderedEquals([
        ReceiptIssue.differentDate,
        ReceiptIssue.recipientUnverified,
      ]),
    );
    expect(issues.every((issue) => issue.rejection == null), isTrue);
  });

  test('reads labelled payment data, ignoring the balance and payer', () {
    final reading = parser.parse(
      'Comprovante Pix enviado\nValor transferido: R \$ 1.234, 56\n'
      'Saldo R\$ 100,00\nData do pagamento: 5 de março de 2025\n'
      'Emissão: 06/03/2025\nRecebedor\nLoja Exemplo\nCNPJ: 12.345.678/0001-90\n'
      'Pagador\nCNPJ: 11.111.111/1111-11',
    );
    expect(reading.amountCents, 123456);
    expect(reading.paymentDate, '2025-03-05');
    expect(reading.transactionStatus, ReceiptStatus.completed);
    expect(reading.recipientCnpj, '12345678000190');
  });

  test('does not infer completion from a field label or an ambiguous date', () {
    final reading = parser.parse(
      r'Comprovante Pix Valor pago: R$ 42,00 01/12/2025 02/12/2025',
    );
    expect(reading.transactionStatus, ReceiptStatus.unknown);
    expect(reading.paymentDate, isNull);
    expect(
      parser.parse('Pix enviado agendado').transactionStatus,
      ReceiptStatus.scheduled,
    );
    expect(
      parser.parse('Pix não enviado').transactionStatus,
      ReceiptStatus.cancelled,
    );
  });
  test('PIX matches all PIX actions regardless of receiving bank', () {
    final context = PaymentChangeContextFactory.makeEligible(
      installmentMethods: [
        make(id: 5, action: 'Pix'),
        make(id: 8, action: 'Pix'),
        make(action: 'Money'),
      ],
    );
    expect(parser.parse('PIX banco destino: 001').matchingMethodIds(context), {
      5,
      8,
    });
    expect(parser.parse('PIX').matchingMethodIds(context), {5, 8});
  });

  test('card form distinguishes debit and credit without a terminal', () {
    final context = PaymentChangeContextFactory.makeEligible(
      installmentMethods: [
        make(id: 5, action: 'CreditCard', formType: 'DebitCard'),
        make(id: 6, action: 'CreditCard', formType: 'CreditCard'),
      ],
    );
    expect(parser.parse('Crédito').matchingMethodIds(context), {6});
    expect(parser.parse('Débito').matchingMethodIds(context), {5});
  });

  test('bank transfer requires manual selection', () {
    final context = PaymentChangeContextFactory.makeEligible(
      installmentMethods: [
        make(id: 5, action: 'Money'),
        make(id: 8, action: 'Pix'),
      ],
    );
    expect(
      parser.parse('TED Banco destino: 001').matchingMethodIds(context),
      isEmpty,
    );
  });

  test('future dates and blocked sales cannot produce suggestions', () {
    final receipt = parser.parse(
      r'Comprovante PIX realizado R$ 41,90 01/12/2026',
    );
    final today = DateTime(2026, 11, 30);
    expect(
      receipt.rejectionFor(PaymentChangeContextFactory.makeEligible(), today),
      ReceiptResolution.invalidStatus,
    );
    expect(
      receipt.rejectionFor(PaymentChangeContextFactory.makeBlocked(), today),
      ReceiptResolution.unavailable,
    );
  });
}
