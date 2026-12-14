import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class SaleMovementModel extends SaleMovementEntity {
  const SaleMovementModel._({
    required super.totalRecords,
    required super.recordsByPage,
    required super.recordsOnThisPage,
    required super.totalPages,
    required super.actualPage,
    required super.collection,
  });

  factory SaleMovementModel.fromJson(Map json) => SaleMovementModel._(
    totalRecords: json['totalRecords'] as int,
    recordsByPage: json['recordsByPage'] as int,
    recordsOnThisPage: json['recordsOnThisPage'] as int,
    totalPages: json['totalPages'] as int,
    actualPage: json['actualPage'] as int,
    collection: (json['collection'] as List)
        .map((item) => SaleMovementItemModel.fromJson(item as Map))
        .toList(),
  );

  factory SaleMovementModel.fromEntity(SaleMovementEntity entity) =>
      SaleMovementModel._(
        totalRecords: entity.totalRecords,
        recordsByPage: entity.recordsByPage,
        recordsOnThisPage: entity.recordsOnThisPage,
        totalPages: entity.totalPages,
        actualPage: entity.actualPage,
        collection: entity.collection
            .map((item) => SaleMovementItemModel.fromEntity(item))
            .toList(),
      );

  SaleMovementEntity toEntity() => SaleMovementEntity(
    totalRecords: totalRecords,
    recordsByPage: recordsByPage,
    recordsOnThisPage: recordsOnThisPage,
    totalPages: totalPages,
    actualPage: actualPage,
    collection: collection
        .map((item) => (item as SaleMovementItemModel).toEntity())
        .toList(),
  );

  Map toJson() => {
    'totalRecords': totalRecords,
    'recordsByPage': recordsByPage,
    'recordsOnThisPage': recordsOnThisPage,
    'totalPages': totalPages,
    'actualPage': actualPage,
    'collection': collection
        .map((item) => (item as SaleMovementItemModel).toJson())
        .toList(),
  };
}
