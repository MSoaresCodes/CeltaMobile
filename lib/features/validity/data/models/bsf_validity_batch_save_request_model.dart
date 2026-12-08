import 'package:celta_inventario/features/validity/data/models/models.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';

class BSFValidityBatchSaveRequestModel
    extends BSFValidityBatchSaveRequestEntity {
  BSFValidityBatchSaveRequestModel({
    required super.enterpriseCode,
    required super.productCode,
    required super.productPackingCode,
    required super.inserts,
    required super.updates,
    required super.deletedCodes,
  });

  factory BSFValidityBatchSaveRequestModel.fromJson(Map json) =>
      BSFValidityBatchSaveRequestModel(
        enterpriseCode: json['enterpriseCode'] as int,
        productCode: json['productCode'] as int,
        productPackingCode: json['productPackingCode'] as int,
        inserts: (json['inserts'] as List? ?? [])
            .map((row) => BSFValidityInsertRowModel.fromJson(row as Map))
            .toList(),
        updates: (json['updates'] as List? ?? [])
            .map((row) => BSFValidityUpdateRowModel.fromJson(row as Map))
            .toList(),
        deletedCodes: (json['deletedCodes'] as List? ?? []).cast<int>(),
      );

  factory BSFValidityBatchSaveRequestModel.fromEntity(
    BSFValidityBatchSaveRequestEntity entity,
  ) => BSFValidityBatchSaveRequestModel(
    enterpriseCode: entity.enterpriseCode,
    productCode: entity.productCode,
    productPackingCode: entity.productPackingCode,
    inserts: entity.inserts,
    updates: entity.updates,
    deletedCodes: entity.deletedCodes,
  );

  Map toJson() => {
    'enterpriseCode': enterpriseCode,
    'productCode': productCode,
    'productPackingCode': productPackingCode,
    'inserts': inserts
        .map((row) => BSFValidityInsertRowModel.fromEntity(row).toJson())
        .toList(),
    'updates': updates
        .map((row) => BSFValidityUpdateRowModel.fromEntity(row).toJson())
        .toList(),
    'deletedCodes': deletedCodes,
  };

  BSFValidityBatchSaveRequestEntity toEntity() =>
      BSFValidityBatchSaveRequestEntity(
        enterpriseCode: enterpriseCode,
        productCode: productCode,
        productPackingCode: productPackingCode,
        inserts: [
          for (final row in inserts)
            if (row is BSFValidityInsertRowModel) row.toEntity() else row,
        ],
        updates: [
          for (final row in updates)
            if (row is BSFValidityUpdateRowModel) row.toEntity() else row,
        ],
        deletedCodes: deletedCodes,
      );
}
