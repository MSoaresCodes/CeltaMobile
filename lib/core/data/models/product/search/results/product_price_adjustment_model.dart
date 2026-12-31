import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductPriceAdjustmentModel extends ProductPriceAdjustmentEntity {
  const ProductPriceAdjustmentModel({
    super.classCode,
    super.inClass,
    super.isFatherOfGrate,
    super.isChildOfGrate,
    super.alterationPriceForAllPackings,
    super.markUpdateClassInAdjustSalePriceIndividual,
  });
  factory ProductPriceAdjustmentModel.fromEntity(
    ProductPriceAdjustmentEntity value,
  ) => ProductPriceAdjustmentModel(
    classCode: value.classCode,
    inClass: value.inClass,
    isFatherOfGrate: value.isFatherOfGrate,
    isChildOfGrate: value.isChildOfGrate,
    alterationPriceForAllPackings: value.alterationPriceForAllPackings,
    markUpdateClassInAdjustSalePriceIndividual:
        value.markUpdateClassInAdjustSalePriceIndividual,
  );
  ProductPriceAdjustmentEntity toEntity() => ProductPriceAdjustmentEntity(
    classCode: classCode,
    inClass: inClass,
    isFatherOfGrate: isFatherOfGrate,
    isChildOfGrate: isChildOfGrate,
    alterationPriceForAllPackings: alterationPriceForAllPackings,
    markUpdateClassInAdjustSalePriceIndividual:
        markUpdateClassInAdjustSalePriceIndividual,
  );
  factory ProductPriceAdjustmentModel.fromJson(Map json) =>
      ProductPriceAdjustmentModel(
        classCode: json['classCode'],
        inClass: json['inClass'],
        isFatherOfGrate: json['isFatherOfGrate'],
        isChildOfGrate: json['isChildOfGrate'],
        alterationPriceForAllPackings: json['alterationPriceForAllPackings'],
        markUpdateClassInAdjustSalePriceIndividual:
            json['markUpdateClassInAdjustSalePriceIndividual'],
      );
  Map toJson() => {
    'classCode': ?classCode,
    'inClass': ?inClass,
    'isFatherOfGrate': ?isFatherOfGrate,
    'isChildOfGrate': ?isChildOfGrate,
    'alterationPriceForAllPackings': ?alterationPriceForAllPackings,
    'markUpdateClassInAdjustSalePriceIndividual':
        ?markUpdateClassInAdjustSalePriceIndividual,
  };
}
