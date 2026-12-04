import 'package:celta_inventario/features/sale_request/domain/entities/bsf/bsf.dart';
import 'package:equatable/equatable.dart';

class BSFProductFreightEntity extends Equatable {
  final BSFValueTypeEntity? discount;
  final BSFValueTypeEntity? increment;
  final double? value;

  const BSFProductFreightEntity({
    required this.discount,
    required this.increment,
    required this.value,
  });

  @override
  List<Object?> get props => [discount, increment, value];
}
