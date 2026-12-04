import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class BSFValidityInsertRequestEntity extends Equatable {
  final int enterpriseCode;
  final List<BSFValidityInsertRowEntity> rows;

  BSFValidityInsertRequestEntity({
    required this.enterpriseCode,
    required List<BSFValidityInsertRowEntity> rows,
  }) : rows = List.unmodifiable(rows);

  @override
  List<Object?> get props => [enterpriseCode, rows];
}
