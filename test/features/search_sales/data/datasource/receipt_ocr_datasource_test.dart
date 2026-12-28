import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pick refuses unsupported desktop capture', () async {
    await expectLater(
      const ReceiptOcrDatasource().pick(),
      throwsUnsupportedError,
    );
  });

  test('release ignores files on unsupported platforms', () async {
    await const ReceiptOcrDatasource().release('unused');
  });

  const parser = ReceiptParser();
  const pix = r'Comprovante Pix realizado R$ 1.234,56 01/12/2026';
  test('read refuses unsupported desktop OCR', () async {
    await expectLater(
      const ReceiptOcrDatasource().read('unused'),
      throwsUnsupportedError,
    );
  });
  test('reads Brazilian Pix without using payer identity', () {
    final value = parser.parse(
      '$pix CNPJ do pagador: 11.111.111/1111-11 CNPJ do recebedor: 12.345.678/0001-90',
    );
    expect(value.amountCents, 123456);
    expect(value.paymentDate, '2026-12-01');
    expect(value.recipientCnpj, '12345678000190');
    expect(value.paymentType, ReceiptMethod.pix);
    expect(value.transactionStatus, ReceiptStatus.completed);
  });
  test('does not guess amounts or dates', () {
    expect(parser.parse(pix + r' R$ 9,00').amountCents, isNull);
    expect(parser.parse('31/02/2026').paymentDate, isNull);
    expect(parser.parse('ilegível').transactionStatus, ReceiptStatus.unknown);
    expect(parser.parse('Pix crédito').paymentType, ReceiptMethod.unknown);
  });
  test('unsafe statuses override completed text', () {
    for (final word in [
      'agendado',
      'pendente',
      'cancelado',
      'estornado',
      'não aprovado',
    ]) {
      expect(
        parser.parse('$pix $word').transactionStatus,
        isNot(ReceiptStatus.completed),
      );
    }
  });
  test('recognizes card and bank transfer labels', () {
    expect(parser.parse('Via cliente crédito 3x').installmentCount, 3);
    expect(
      parser.parse('Débito aprovado').paymentType,
      ReceiptMethod.debitCard,
    );
    expect(
      parser.parse('Transferência bancária').paymentType,
      ReceiptMethod.bankTransfer,
    );
  });
}
