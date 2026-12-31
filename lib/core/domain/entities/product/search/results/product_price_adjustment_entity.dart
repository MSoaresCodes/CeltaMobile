import 'package:equatable/equatable.dart';

class ProductPriceAdjustmentEntity extends Equatable {
  final int? classCode;
  final bool? inClass;
  final bool? isFatherOfGrate;
  final bool? isChildOfGrate;
  final bool? alterationPriceForAllPackings;
  final bool? markUpdateClassInAdjustSalePriceIndividual;
  const ProductPriceAdjustmentEntity({
    this.classCode,
    this.inClass,
    this.isFatherOfGrate,
    this.isChildOfGrate,
    this.alterationPriceForAllPackings,
    this.markUpdateClassInAdjustSalePriceIndividual,
  });
  @override
  List<Object?> get props => [
    classCode,
    inClass,
    isFatherOfGrate,
    isChildOfGrate,
    alterationPriceForAllPackings,
    markUpdateClassInAdjustSalePriceIndividual,
  ];
}
