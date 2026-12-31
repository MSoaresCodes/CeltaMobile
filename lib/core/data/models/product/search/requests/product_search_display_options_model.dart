import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductSearchDisplayOptionsModel
    extends ProductSearchDisplayOptionsEntity {
  const ProductSearchDisplayOptionsModel({
    required super.hidePrice,
    required super.hideWholesale,
    required super.hideCost,
    required super.hideStock,
    required super.hideEans,
    required super.hideInfo,
  });
  factory ProductSearchDisplayOptionsModel.fromEntity(
    ProductSearchDisplayOptionsEntity value,
  ) => ProductSearchDisplayOptionsModel(
    hidePrice: value.hidePrice,
    hideWholesale: value.hideWholesale,
    hideCost: value.hideCost,
    hideStock: value.hideStock,
    hideEans: value.hideEans,
    hideInfo: value.hideInfo,
  );
  ProductSearchDisplayOptionsEntity toEntity() =>
      ProductSearchDisplayOptionsEntity(
        hidePrice: hidePrice,
        hideWholesale: hideWholesale,
        hideCost: hideCost,
        hideStock: hideStock,
        hideEans: hideEans,
        hideInfo: hideInfo,
      );
  factory ProductSearchDisplayOptionsModel.fromJson(Map json) =>
      ProductSearchDisplayOptionsModel(
        hidePrice: json['hidePrice'] == true,
        hideWholesale: json['hideWholesale'] == true,
        hideCost: json['hideCost'] == true,
        hideStock: json['hideStock'] == true,
        hideEans: json['hideEans'] == true,
        hideInfo: json['hideInfo'] == true,
      );
  Map toJson() => {
    'hidePrice': hidePrice,
    'hideWholesale': hideWholesale,
    'hideCost': hideCost,
    'hideStock': hideStock,
    'hideEans': hideEans,
    'hideInfo': hideInfo,
  };
}
