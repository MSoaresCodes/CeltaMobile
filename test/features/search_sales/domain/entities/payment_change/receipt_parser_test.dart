import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = ReceiptParser();
  // Preserve OCR noise and column order with synthetic identifiers.
  const pagBank = '''7
(O PagBank
28/DEZ/2026 18:43
************1234
tES T CO2RC.AT
VIA ESTABELEC IMENTO
AUTO:123456
CNPJ: 12.345.678/0001-95
CV:123456
LABELVISA CREDITO
AID:A0000000031010
R1.546, 78
VENDA CREDITO VISA
AUTORIZADO CON SENHA
LOJA COHERCIO DE BEBIDS E
NSU: 123456789012
SNPOS:1234567890
ARQC:ABCDEF1234567890''';

  test('reads a split PagBank copy with a faded currency sign', () {
    final reading = parser.parse(pagBank);
    expect(reading.documentType, ReceiptDocument.terminalReceipt);
    expect(reading.paymentType, ReceiptMethod.creditCard);
    expect(reading.installmentCount, 1);
    expect(reading.transactionStatus, ReceiptStatus.completed);
    expect(reading.cardBrand, ReceiptCardBrand.visa);
    expect(reading.acquirer, ReceiptAcquirer.pagBank);
    expect(reading.amountCents, 154678);
    expect(reading.currency, 'BRL');
    expect(reading.paymentDate, '2026-12-28');
    expect(reading.transactionReference, '123456789012');
    expect(reading.recipientCnpj, '12345678000195');
    expect(
      reading.issuesFor(
        today: DateTime(2026, 12, 29),
        saleDate: DateTime(2026, 12, 28),
        netCents: 154678,
        enterpriseCnpj: '12.345.678/0001-95',
      ),
      isEmpty,
    );
  });

  test('defaults missing card counts to one and preserves explicit counts', () {
    for (final entry in {
      'VENDA CREDITO VISA': 1,
      'DEBITO': 1,
      'CREDITO A VISTA': 1,
      'CREDITO 01X': 1,
      'CREDITO PARCELADO 03 X': 3,
      'CREDITO 4 parcelas': 4,
      r'CREDITO R$ 41,90 Parcelas: 05': 5,
      'CREDITO 2X 3X': null,
      'CREDITO 0X': null,
      'PIX': null,
    }.entries) {
      expect(
        parser.parse(entry.key).installmentCount,
        entry.value,
        reason: entry.key,
      );
    }
  });

  test('combines OCR variations independently of field order', () {
    for (final copy in [
      'VIA ESTABELEC IMENTO',
      'VIA DO ESTABELECIHENTO',
      'VIAESTABELECIMENTO',
      'VIA DO CLI ENTE',
      'VIA\nESTA BELECI MENTO',
      'VIA CLIENTE',
      'V IA D O ESTABELECIMENTO',
    ]) {
      for (final method in {
        'CRÉ DI TO': ReceiptMethod.creditCard,
        'DEBI TO': ReceiptMethod.debitCard,
      }.entries) {
        for (final amount in [
          r'R$1.546,78',
          r'R $ 1. 546, 78',
          'RS1546,78',
          'BRL 1546.78',
          'R1.546, 78',
          'R 1546,78',
          r'$1546,78',
          's1.546,78',
          'TOTAL: R 1.546,78',
          'R\n1.546,78',
          'R\u00a01.546,78',
        ]) {
          for (final merchant in [
            'CNPJ:12345678000195',
            'C N P J : 12. 345. 678 / O001-95',
          ]) {
            final fields = [
              'Stone',
              copy,
              merchant,
              'VENDA ${method.key} VISA',
              amount,
              '28/12/2026 18:43',
            ];
            for (final raw in [
              fields.join('\n'),
              fields.reversed.join('\r\n'),
            ]) {
              final reading = parser.parse(raw);
              expect(reading.paymentType, method.value, reason: raw);
              expect(
                reading.documentType,
                ReceiptDocument.terminalReceipt,
                reason: raw,
              );
              expect(
                reading.transactionStatus,
                ReceiptStatus.completed,
                reason: raw,
              );
              expect(reading.amountCents, 154678, reason: raw);
              expect(reading.recipientCnpj, '12345678000195', reason: raw);
            }
          }
        }
      }
    }
  });

  test(
    'requires sale, approval and terminal evidence without a copy label',
    () {
      const sale = 'VENDA CREDITO VISA\nAUTORIZADO COM SENHA\nNSU: 123456';
      expect(parser.parse(sale).documentType, ReceiptDocument.terminalReceipt);
      for (final incomplete in [
        'VENDA CREDITO VISA\nNSU: 123456',
        'CREDITO VISA AUTORIZADO NSU: 123456',
        'VENDA CREDITO AUTORIZADO',
        'PIX AUTORIZADO NSU: 123456',
      ]) {
        expect(parser.parse(incomplete).documentType, ReceiptDocument.unknown);
      }
    },
  );

  test('negative evidence overrides copy and authorization', () {
    for (final status in {
      'NÃO AUTORIZADO': ReceiptStatus.cancelled,
      'NA0 AUT0RIZADO': ReceiptStatus.cancelled,
      'NÃO: AUTORIZADA': ReceiptStatus.cancelled,
      'NÃO PERMITIDA': ReceiptStatus.cancelled,
      'NÃO FOI APROVADA': ReceiptStatus.cancelled,
      'NEGADA': ReceiptStatus.cancelled,
      'CANCELAMENTO': ReceiptStatus.cancelled,
      'ESTOR NADO': ReceiptStatus.reversed,
      'PEN DENTE': ReceiptStatus.pending,
      'AGENDADO': ReceiptStatus.scheduled,
      'PRÉ-AUTORIZAÇÃO': ReceiptStatus.unknown,
    }.entries) {
      expect(
        parser.parse('$pagBank\n${status.key}').transactionStatus,
        status.value,
        reason: status.key,
      );
    }
  });

  test('normalizes duplicate values and refuses conflicting evidence', () {
    final repeated = parser.parse('$pagBank\nR\$1546,78\nCNPJ:12345678000195');
    expect(repeated.amountCents, 154678);
    expect(repeated.recipientCnpj, '12345678000195');
    for (final extra in [r'R$10,00', 'R10,00', r'Valor pago: R$ 10,00']) {
      expect(parser.parse('$pagBank\n$extra').amountCents, isNull);
    }
    expect(
      parser.parse('$pagBank\nCNPJ: 11.222.333/0001-81').recipientCnpj,
      isNull,
    );
    expect(parser.parse('$pagBank\nQUEM PAGOU').recipientCnpj, isNull);
    expect(parser.parse('$pagBank\nDEBITO').paymentType, ReceiptMethod.unknown);
    expect(parser.parse('$pagBank\nPIX').paymentType, ReceiptMethod.unknown);
  });

  test('reads a PagBank debit slip with Bs in place of the reais sign', () {
    const slip = '''(O PagBank
28/DEZ/2026 18:43
CNPJ: 12.345.678/0001-95
VIA ESTABELECIMENTO
AUTO:123456
VENDA DEBIT0 VISA
AUTORIZADO COM SENHA
LABEL :VISA DEBITO
AID:A0000000031010
Bs1.546,78
NSU: 123456789012''';
    final reading = parser.parse(slip);
    expect(reading.amountCents, 154678);
    expect(reading.currency, 'BRL');
    expect(reading.paymentType, ReceiptMethod.debitCard);
    expect(reading.cardBrand, ReceiptCardBrand.visa);
    expect(
      parser.parse('VENDA DEBIT0 VISA').paymentType,
      ReceiptMethod.debitCard,
    );
    expect(parser.parse('$slip\nR\$10,00').amountCents, isNull);
    expect(parser.parse(slip.replaceFirst('CNPJ', 'REF')).amountCents, isNull);
    expect(
      parser.parse('Comprovante PIX enviado\nBs1.546,78').amountCents,
      isNull,
    );
  });

  test('never guesses amounts from unrelated fields or bank text', () {
    for (final field in [
      'NSU: R1.546,78',
      'REF R1.546,78',
      'R1.546,7',
      'R1.54,78',
      'R1.546,789',
      '1.546,78',
      'R0,00',
    ]) {
      expect(
        parser.parse(pagBank.replaceFirst('R1.546, 78', field)).amountCents,
        isNull,
        reason: field,
      );
    }
    expect(
      parser.parse('Comprovante PIX enviado\nR1.546,78').amountCents,
      isNull,
    );
  });
}
