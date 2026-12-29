import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class ReceiptMethodMatchEntity extends Equatable {
  final List<PaymentChangeReplacementMethodEntity> candidates;
  final bool hasRestriction;
  final bool acquirerMismatch;
  final PaymentChangeReplacementMethodEntity? automaticMethod;

  ReceiptMethodMatchEntity._({
    required List<PaymentChangeReplacementMethodEntity> candidates,
    required this.hasRestriction,
    required this.acquirerMismatch,
    required this.automaticMethod,
  }) : candidates = List.unmodifiable(candidates);

  factory ReceiptMethodMatchEntity.resolve(
    ReceiptReadingEntity receipt,
    PaymentChangeContextEntity sale,
    List<PaymentChangeReplacementMethodEntity> available,
  ) {
    final ids = receipt.matchingMethodIds(sale);
    final restricted = sale.replacementOptions?.restrictedMethods ?? const [];
    final hasRestriction = restricted.any((method) => ids.contains(method.id));
    ids.removeAll(restricted.map((method) => method.id));
    final eligible = available
        .where((method) => ids.contains(method.id))
        .toList();
    final brand = receipt.cardBrand;
    final candidates = brand == null
        ? eligible
        : eligible
              .where(
                (method) =>
                    ReceiptCardBrand.detect(method.description) == brand,
              )
              .toList();

    // A brand in the description alone cannot disambiguate ERP methods.
    final acquirer = receipt.acquirer;
    final matches = acquirer == null
        ? candidates
        : candidates
              .where((method) => acquirer.matchesMethod(method.description))
              .toList();
    final canSelect = acquirer == null
        ? eligible.length == 1
        : brand != null && !brand.isAcquirer;
    return ReceiptMethodMatchEntity._(
      candidates: candidates,
      hasRestriction: hasRestriction,
      acquirerMismatch: candidates.isNotEmpty && matches.isEmpty,
      automaticMethod: canSelect ? matches.singleOrNull : null,
    );
  }

  @override
  List<Object?> get props => [
    candidates,
    hasRestriction,
    acquirerMismatch,
    automaticMethod,
  ];
}
