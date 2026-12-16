import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../payment_change_context_factory.dart';

void main() {
  test('blocked context requires only identity and reason', () {
    final context = PaymentChangeContextFactory.makeBlocked();

    expect(context.eligible, isFalse);
    expect(context.enterpriseId, 3);
    expect(context.movementId, 701);
    expect(context.reason, PaymentChangeBlockReason.saleCancelled);
    expect(context.revision, isNull);
    expect(context.customer, isNull);
    expect(context.groups, isEmpty);
    expect(context, PaymentChangeContextFactory.makeBlocked());
  });

  test('eligible context preserves the schedule and separate method lists', () {
    final methods = [PaymentChangeContextFactory.makeMethod()];
    final context = PaymentChangeContextFactory.makeEligible(
      defaultMethods: methods,
    );
    methods.clear();

    expect(context.eligible, isTrue);
    expect(context.reason, isNull);
    expect(context.revision, 'r7');
    expect(context.customer?.id, 10);
    expect(context.covenantId, 9);
    expect(context.netAmountInCents, 4190);
    expect(context.groups.single.dueCents, 4190);
    expect(context.defaultPaymentMethods.single.action, 'Cash');
    expect(context.installmentPaymentMethods.map((method) => method.action), [
      'Cash',
      'Check',
    ]);
    expect(context.conditions.single.internalReadSale, isTrue);
    expect(context.defaultPaymentMethods.clear, throwsUnsupportedError);
    expect(context.installmentPaymentMethods.clear, throwsUnsupportedError);
    expect(context.covenants.clear, throwsUnsupportedError);
    expect(context.groups.clear, throwsUnsupportedError);
    expect(context.conditions.clear, throwsUnsupportedError);
    expect(context, PaymentChangeContextFactory.makeEligible());
  });
}
