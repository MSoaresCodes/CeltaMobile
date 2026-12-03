import 'package:equatable/equatable.dart';

class BSFValidityDeleteGroupEntity extends Equatable {
  final int enterpriseCode;
  final int productPackingCode;

  const BSFValidityDeleteGroupEntity({
    required this.enterpriseCode,
    required this.productPackingCode,
  });

  @override
  List<Object?> get props => [enterpriseCode, productPackingCode];
}
