import 'package:celta_inventario/features/validity/data/models/models.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';

class BSFValidityInsertRequestModel extends BSFValidityInsertRequestEntity {
  BSFValidityInsertRequestModel({
    required super.enterpriseCode,
    required super.rows,
  });

  factory BSFValidityInsertRequestModel.fromJson(Map json) =>
      BSFValidityInsertRequestModel(
        enterpriseCode: json['enterpriseCode'] as int,
        rows: (json['rows'] as List)
            .map((row) => BSFValidityInsertRowModel.fromJson(row as Map))
            .toList(),
      );

  Map toJson() => {
    'enterpriseCode': enterpriseCode,
    'rows': rows
        .map((row) => BSFValidityInsertRowModel.fromEntity(row).toJson())
        .toList(),
  };

  factory BSFValidityInsertRequestModel.fromEntity(
    BSFValidityInsertRequestEntity entity,
  ) => BSFValidityInsertRequestModel(
    enterpriseCode: entity.enterpriseCode,
    rows: entity.rows.map(BSFValidityInsertRowModel.fromEntity).toList(),
  );

  BSFValidityInsertRequestEntity toEntity() => BSFValidityInsertRequestEntity(
    enterpriseCode: enterpriseCode,
    rows: [
      for (final row in rows)
        if (row is BSFValidityInsertRowModel) row.toEntity() else row,
    ],
  );
}
