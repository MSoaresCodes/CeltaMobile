import 'package:equatable/equatable.dart';

/// Sections eligible for display before the user requests details.
class ProductDetailAvailabilityEntity extends Equatable {
  final bool prices;
  final bool stocks;
  final bool addresses;
  final bool purchaseHistory;
  final bool costs;
  final bool margins;
  const ProductDetailAvailabilityEntity({
    this.prices = false,
    this.stocks = false,
    this.addresses = false,
    this.purchaseHistory = false,
    this.costs = false,
    this.margins = false,
  });
  bool get hasAny =>
      prices || stocks || addresses || purchaseHistory || costs || margins;

  @override
  List<Object?> get props => [
    prices,
    stocks,
    addresses,
    purchaseHistory,
    costs,
    margins,
  ];
}
