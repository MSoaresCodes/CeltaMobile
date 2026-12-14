import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class SaleMovementCustomerModel extends SaleMovementCustomerEntity {
  const SaleMovementCustomerModel._({
    required super.saleMovementId,
    required super.id,
    required super.name,
    required super.cpfCnpj,
  });

  factory SaleMovementCustomerModel.fromJson(Map json) =>
      SaleMovementCustomerModel._(
        saleMovementId: json['saleMovementId'] as int?,
        id: json['id'] as int?,
        name: json['name'] as String?,
        cpfCnpj: json['cpfCnpj'] as String?,
      );

  factory SaleMovementCustomerModel.fromEntity(
    SaleMovementCustomerEntity entity,
  ) => SaleMovementCustomerModel._(
    saleMovementId: entity.saleMovementId,
    id: entity.id,
    name: entity.name,
    cpfCnpj: entity.cpfCnpj,
  );

  SaleMovementCustomerEntity toEntity() => SaleMovementCustomerEntity(
    saleMovementId: saleMovementId,
    id: id,
    name: name,
    cpfCnpj: cpfCnpj,
  );

  Map toJson() => {
    'saleMovementId': saleMovementId,
    'id': id,
    'name': name,
    'cpfCnpj': cpfCnpj,
  };
}
