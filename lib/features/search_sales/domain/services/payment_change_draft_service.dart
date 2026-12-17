import 'dart:math' as math;

import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

typedef PaymentChangePortionCoverage = ({
  int allocatedCents,
  int inheritedCents,
  int uncoveredCents,
  int overpaidCents,
  int overpaymentDifferenceCents,
});

class PaymentChangeDraftService {
  const PaymentChangeDraftService();

  /// Calculates how a draft portion covers its amount due. Any positive
  /// shortfall inherits the group's default method when one is selected.
  ///
  /// A positive overpayment difference still needs change or credit. A
  /// negative difference means the draft claims more than the excess paid.
  PaymentChangePortionCoverage calculatePortionCoverage(
    PaymentChangePortionEntity portion, {
    required int? defaultMethodId,
  }) {
    final allocatedCents = portion.allocations.fold(
      0,
      (total, allocation) => total + allocation.amountCents,
    );
    final shortfallCents = math.max(0, portion.amountCents - allocatedCents);
    final overpaidCents = math.max(0, allocatedCents - portion.amountCents);

    return (
      allocatedCents: allocatedCents,
      inheritedCents: defaultMethodId == null ? 0 : shortfallCents,
      uncoveredCents: defaultMethodId == null ? shortfallCents : 0,
      overpaidCents: overpaidCents,
      overpaymentDifferenceCents:
          overpaidCents - portion.changeCents - portion.financialCreditCents,
    );
  }
}
