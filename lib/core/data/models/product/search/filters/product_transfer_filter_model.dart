import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductTransferFilterModel extends ProductTransferFilterEntity {
  const ProductTransferFilterModel({
    required super.originCode,
    required super.destinationCode,
    required super.requestTypeCode,
  });
  factory ProductTransferFilterModel.fromEntity(
    ProductTransferFilterEntity value,
  ) => ProductTransferFilterModel(
    originCode: value.originCode,
    destinationCode: value.destinationCode,
    requestTypeCode: value.requestTypeCode,
  );
  ProductTransferFilterEntity toEntity() => ProductTransferFilterEntity(
    originCode: originCode,
    destinationCode: destinationCode,
    requestTypeCode: requestTypeCode,
  );
  factory ProductTransferFilterModel.fromJson(Map json) =>
      ProductTransferFilterModel(
        originCode: json['originCode'],
        destinationCode: json['destinationCode'],
        requestTypeCode: json['requestTypeCode'],
      );
  Map toJson() => {
    'originCode': originCode,
    'destinationCode': destinationCode,
    'requestTypeCode': requestTypeCode,
  };
}
