import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';

class BSFPriceTableModel extends BSFPriceTableEntity {
  const BSFPriceTableModel({
    required super.code,
    required super.name,
    required super.allowsOffer,
    required super.minimumQuantity,
    required super.userCanChange,
  });

  factory BSFPriceTableModel.fromJson(Map json) => BSFPriceTableModel(
    code: json['Code'] as int,
    name: json['Name'] as String,
    allowsOffer: json['AllowsOffer'] as bool,
    minimumQuantity: json['MinimumQuantity'] as num,
    userCanChange: json['UserCanChange'] as bool,
  );

  Map toJson() => {
    'Code': code,
    'Name': name,
    'AllowsOffer': allowsOffer,
    'MinimumQuantity': minimumQuantity,
    'UserCanChange': userCanChange,
  };

  factory BSFPriceTableModel.fromEntity(BSFPriceTableEntity entity) =>
      BSFPriceTableModel(
        code: entity.code,
        name: entity.name,
        allowsOffer: entity.allowsOffer,
        minimumQuantity: entity.minimumQuantity,
        userCanChange: entity.userCanChange,
      );

  BSFPriceTableEntity toEntity() => BSFPriceTableEntity(
    code: code,
    name: name,
    allowsOffer: allowsOffer,
    minimumQuantity: minimumQuantity,
    userCanChange: userCanChange,
  );
}
