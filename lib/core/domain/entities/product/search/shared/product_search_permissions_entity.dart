import 'package:equatable/equatable.dart';

class ProductSearchPermissionsEntity extends Equatable {
  final bool canViewCosts;
  final bool canViewMargins;
  final bool canViewStocks;
  final bool canViewPurchaseHistory;
  final bool canViewAddresses;
  final bool canViewPrices;
  const ProductSearchPermissionsEntity({
    this.canViewCosts = false,
    this.canViewMargins = false,
    this.canViewStocks = false,
    this.canViewPurchaseHistory = false,
    this.canViewAddresses = false,
    this.canViewPrices = false,
  });
  @override
  List<Object?> get props => [
    canViewCosts,
    canViewMargins,
    canViewStocks,
    canViewPurchaseHistory,
    canViewAddresses,
    canViewPrices,
  ];
}
