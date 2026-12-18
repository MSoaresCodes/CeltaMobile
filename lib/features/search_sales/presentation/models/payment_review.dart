import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

extension PaymentPortionAmounts on PaymentChangePortionEntity {
  int get remainingCents {
    final allocated = allocations.fold<int>(
      0,
      (sum, row) => sum + row.amountCents,
    );
    return allocated < amountCents ? amountCents - allocated : 0;
  }
}

class PaymentReview {
  final PaymentChangeContextEntity context;
  final PaymentChangeDraftEntity draft;

  PaymentReview(this.context, this.draft);

  factory PaymentReview.original(PaymentChangeContextEntity original) =>
      PaymentReview(
        original,
        PaymentChangeDraftEntity(
          groups: original.groups,
          discount: original.discount,
          surcharge: original.surcharge,
        ),
      );

  late final methods = {
    for (final m in [
      ...context.defaultPaymentMethods,
      ...context.installmentPaymentMethods,
    ])
      m.id: m,
  };

  bool get hasInvalidMethods {
    final defaults = context.defaultPaymentMethods.map((m) => m.id).toSet();
    final installments = context.installmentPaymentMethods
        .map((m) => m.id)
        .toSet();
    for (final group in draft.groups) {
      if (group.defaultMethodId != null &&
          !defaults.contains(group.defaultMethodId)) {
        return true;
      }
      for (final row in group.portions) {
        if (row.remainingCents > 0 && group.defaultMethodId == null) {
          return true;
        }
        if (row.allocations.any((a) => !installments.contains(a.methodId))) {
          return true;
        }
      }
    }
    return false;
  }

  int get covenantCents {
    var total = 0;
    for (final group in draft.groups) {
      for (final row in group.portions) {
        if (methods[group.defaultMethodId]?.action == 'Covenant') {
          total += row.remainingCents;
        }
        for (final split in row.allocations) {
          if (methods[split.methodId]?.action == 'Covenant') {
            total += split.amountCents;
          }
        }
      }
    }
    return total;
  }
}
