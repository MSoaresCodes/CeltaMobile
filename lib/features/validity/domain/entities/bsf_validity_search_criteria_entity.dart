import 'package:equatable/equatable.dart';

class BSFValiditySearchCriteriaEntity extends Equatable {
  final int enterpriseCode;
  final List<int>? productPackingCodes;
  final DateTime? initialValidityDate;
  final DateTime? finalValidityDate;

  BSFValiditySearchCriteriaEntity({
    required this.enterpriseCode,
    List<int>? productPackingCodes,
    this.initialValidityDate,
    this.finalValidityDate,
  }) : productPackingCodes = productPackingCodes == null
           ? null
           : List<int>.unmodifiable(productPackingCodes);

  @override
  List<Object?> get props => [
    enterpriseCode,
    productPackingCodes,
    initialValidityDate,
    finalValidityDate,
  ];
}
