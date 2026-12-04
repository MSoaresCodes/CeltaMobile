import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class BSFValidityUpdateRequestEntity extends Equatable {
  final int enterpriseCode;
  final List<BSFValidityUpdateRowEntity> rows;

  BSFValidityUpdateRequestEntity({
    required this.enterpriseCode,
    required List<BSFValidityUpdateRowEntity> rows,
  }) : rows = List.unmodifiable(rows);

  @override
  List<Object?> get props => [enterpriseCode, rows];
}
