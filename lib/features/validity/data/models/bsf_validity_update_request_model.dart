import 'package:celta_inventario/features/validity/data/models/models.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';

class BSFValidityUpdateRequestModel extends BSFValidityUpdateRequestEntity {
  BSFValidityUpdateRequestModel({
    required super.enterpriseCode,
    required super.rows,
  });

  factory BSFValidityUpdateRequestModel.fromJson(Map json) =>
      BSFValidityUpdateRequestModel(
        enterpriseCode: json['enterpriseCode'] as int,
        rows: (json['rows'] as List)
            .map((row) => BSFValidityUpdateRowModel.fromJson(row as Map))
            .toList(),
      );

  Map toJson() => {
    'enterpriseCode': enterpriseCode,
    'rows': rows
        .map((row) => BSFValidityUpdateRowModel.fromEntity(row).toJson())
        .toList(),
  };

  factory BSFValidityUpdateRequestModel.fromEntity(
    BSFValidityUpdateRequestEntity entity,
  ) => BSFValidityUpdateRequestModel(
    enterpriseCode: entity.enterpriseCode,
    rows: entity.rows.map(BSFValidityUpdateRowModel.fromEntity).toList(),
  );

  BSFValidityUpdateRequestEntity toEntity() => BSFValidityUpdateRequestEntity(
    enterpriseCode: enterpriseCode,
    rows: [
      for (final row in rows)
        if (row is BSFValidityUpdateRowModel) row.toEntity() else row,
    ],
  );
}
