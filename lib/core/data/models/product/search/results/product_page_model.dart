import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductPageModel extends ProductPageEntity {
  const ProductPageModel({
    required super.actualPage,
    required super.recordsByPage,
    required super.hasMore,
    required super.totalRecords,
    required super.permissions,
    required super.collection,
  });
  factory ProductPageModel.fromEntity(ProductPageEntity value) =>
      ProductPageModel(
        actualPage: value.actualPage,
        recordsByPage: value.recordsByPage,
        hasMore: value.hasMore,
        totalRecords: value.totalRecords,
        permissions: value.permissions,
        collection: value.collection,
      );
  ProductPageEntity toEntity() => ProductPageEntity(
    actualPage: actualPage,
    recordsByPage: recordsByPage,
    hasMore: hasMore,
    totalRecords: totalRecords,
    permissions: permissions,
    collection: collection,
  );

  factory ProductPageModel.fromJson(Map json) => ProductPageModel(
    actualPage: json['actualPage'],
    recordsByPage: json['recordsByPage'],
    totalRecords: json['totalRecords'],
    hasMore: json['hasMore'],
    permissions: json['permissions'] == null
        ? null
        : ProductSearchPermissionsModel.fromJson(
            json['permissions'],
          ).toEntity(),
    collection: (json['collection'] as List)
        .map((row) => ProductSummaryModel.fromJson(row).toEntity())
        .toList(growable: false),
  );
  Map toJson() => {
    'actualPage': actualPage,
    'recordsByPage': recordsByPage,
    'totalRecords': ?totalRecords,
    'hasMore': hasMore,
    if (permissions != null)
      'permissions': ProductSearchPermissionsModel.fromEntity(
        permissions!,
      ).toJson(),
    'collection': collection
        .map((item) => ProductSummaryModel.fromEntity(item).toJson())
        .toList(),
  };
}
