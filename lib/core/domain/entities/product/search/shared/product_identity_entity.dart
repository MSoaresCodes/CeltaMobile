import 'package:equatable/equatable.dart';

class ProductIdentityEntity extends Equatable {
  final int enterpriseCode;
  final int? productCode;
  final int productPackingCode;
  const ProductIdentityEntity({
    required this.enterpriseCode,
    this.productCode,
    required this.productPackingCode,
  });
  @override
  List<Object?> get props => [enterpriseCode, productCode, productPackingCode];
}
