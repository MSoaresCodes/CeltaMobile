import 'package:equatable/equatable.dart';

class ProductSearchDisplayOptionsEntity extends Equatable {
  final bool hidePrice;
  final bool hideWholesale;
  final bool hideCost;
  final bool hideStock;
  final bool hideEans;
  final bool hideInfo;
  const ProductSearchDisplayOptionsEntity({
    this.hidePrice = false,
    this.hideWholesale = false,
    this.hideCost = false,
    this.hideStock = false,
    this.hideEans = false,
    this.hideInfo = false,
  });
  @override
  List<Object?> get props => [
    hidePrice,
    hideWholesale,
    hideCost,
    hideStock,
    hideEans,
    hideInfo,
  ];
}
