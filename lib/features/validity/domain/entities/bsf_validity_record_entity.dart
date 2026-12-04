import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class BSFValidityRecordEntity extends Equatable {
  final int code;
  final int enterpriseCode;
  final int productCode;
  final int productPackingCode;
  final DateTime validityDate;
  final double quantity;
  final String? observations;
  final DateTime updateDate;
  final int userCode;
  final String plu;
  final BSFValidityProductEntity product;

  const BSFValidityRecordEntity({
    required this.code,
    required this.enterpriseCode,
    required this.productCode,
    required this.productPackingCode,
    required this.validityDate,
    required this.quantity,
    this.observations,
    required this.updateDate,
    required this.userCode,
    required this.plu,
    required this.product,
  });

  @override
  List<Object?> get props => [
    code,
    enterpriseCode,
    productCode,
    productPackingCode,
    validityDate,
    quantity,
    observations,
    updateDate,
    userCode,
    plu,
    product,
  ];
}
