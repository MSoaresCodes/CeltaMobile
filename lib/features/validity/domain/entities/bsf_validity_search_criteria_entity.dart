import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class BSFValiditySearchCriteriaEntity extends Equatable {
  final int enterpriseCode;
  final List<int>? productPackingCodes;
  final ValidityDate? initialValidityDate;
  final ValidityDate? finalValidityDate;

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
