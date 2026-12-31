import 'package:equatable/equatable.dart';

class ProductAssociatedStockEntity extends Equatable {
  final String enterprise;
  final double stockBalanceForSale;
  final List<String>? storageAreaAddress;
  const ProductAssociatedStockEntity({
    required this.enterprise,
    required this.stockBalanceForSale,
    this.storageAreaAddress,
  });
  @override
  List<Object?> get props => [
    enterprise,
    stockBalanceForSale,
    storageAreaAddress,
  ];
}
