import 'package:celta_inventario/features/search_sales/domain/services/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../entities/payment_change/payment_change_entity_factory.dart';

void main() {
  const service = PaymentChangeDraftService();

  test(
    'empty allocations inherit the whole amount only with a default method',
    () {
      final portion = PaymentChangeEntityFactory.makePortion(allocations: []);

      expect(service.calculatePortionCoverage(portion, defaultMethodId: 1), (
        allocatedCents: 0,
        inheritedCents: 4190,
        uncoveredCents: 0,
        overpaidCents: 0,
        overpaymentDifferenceCents: 0,
      ));
      expect(
        service
            .calculatePortionCoverage(portion, defaultMethodId: null)
            .uncoveredCents,
        4190,
      );
    },
  );

  test('partial allocations inherit only the remaining amount', () {
    final portion = PaymentChangeEntityFactory.makePortion();

    expect(service.calculatePortionCoverage(portion, defaultMethodId: 1), (
      allocatedCents: 2190,
      inheritedCents: 2000,
      uncoveredCents: 0,
      overpaidCents: 0,
      overpaymentDifferenceCents: 0,
    ));
  });

  test('partial allocations leave a shortfall without a default method', () {
    final portion = PaymentChangeEntityFactory.makePortion();

    expect(service.calculatePortionCoverage(portion, defaultMethodId: null), (
      allocatedCents: 2190,
      inheritedCents: 0,
      uncoveredCents: 2000,
      overpaidCents: 0,
      overpaymentDifferenceCents: 0,
    ));
  });

  test('change and financial credit can account for the full overpayment', () {
    final portion = PaymentChangeEntityFactory.makePortion(
      allocations: [
        PaymentChangeEntityFactory.makeAllocation(),
        PaymentChangeEntityFactory.makeAllocation(id: 42, amountCents: 2500),
      ],
      changeCents: 200,
      financialCreditCents: 300,
    );

    expect(service.calculatePortionCoverage(portion, defaultMethodId: 1), (
      allocatedCents: 4690,
      inheritedCents: 0,
      uncoveredCents: 0,
      overpaidCents: 500,
      overpaymentDifferenceCents: 0,
    ));
  });

  test('reports unassigned overpayment and excess claims in exact cents', () {
    final allocations = [
      PaymentChangeEntityFactory.makeAllocation(amountCents: 4690),
    ];
    final under = PaymentChangeEntityFactory.makePortion(
      allocations: allocations,
      changeCents: 499,
    );
    final over = PaymentChangeEntityFactory.makePortion(
      allocations: allocations,
      financialCreditCents: 501,
    );

    expect(
      service
          .calculatePortionCoverage(under, defaultMethodId: null)
          .overpaymentDifferenceCents,
      1,
    );
    expect(
      service
          .calculatePortionCoverage(over, defaultMethodId: null)
          .overpaymentDifferenceCents,
      -1,
    );
  });
}
