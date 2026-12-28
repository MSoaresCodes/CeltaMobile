import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import 'payment_change_context_factory.dart';

void main() {
  const parser = ReceiptParser();
  const make = PaymentChangeContextFactory.makeMethod;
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
