import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class BSFValidityBatchSaveRequestEntity extends Equatable {
  BSFValidityBatchSaveRequestEntity({
    required this.enterpriseCode,
    required this.productCode,
    required this.productPackingCode,
    List<BSFValidityInsertRowEntity> inserts = const [],
    List<BSFValidityUpdateRowEntity> updates = const [],
    List<int> deletedCodes = const [],
  }) : inserts = List.unmodifiable(inserts),
       updates = List.unmodifiable(updates),
       deletedCodes = List.unmodifiable(deletedCodes);

  final int enterpriseCode;
  final int productCode;
  final int productPackingCode;
  final List<BSFValidityInsertRowEntity> inserts;
  final List<BSFValidityUpdateRowEntity> updates;
  final List<int> deletedCodes;

  @override
  List<Object?> get props => [
    enterpriseCode,
    productCode,
    productPackingCode,
    inserts,
    updates,
    deletedCodes,
  ];
}
