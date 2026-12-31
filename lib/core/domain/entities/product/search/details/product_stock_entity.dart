import 'package:equatable/equatable.dart';

class ProductStockEntity extends Equatable {
  final int enterpriseCode;
  final String enterprise;
  final String stockName;
  final double stockQuantity;
  const ProductStockEntity({
    required this.enterpriseCode,
    required this.enterprise,
    required this.stockName,
    required this.stockQuantity,
  });
  @override
  List<Object?> get props => [
    enterpriseCode,
    enterprise,
    stockName,
    stockQuantity,
  ];
}
