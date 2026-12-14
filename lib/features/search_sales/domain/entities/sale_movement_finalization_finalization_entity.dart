import 'package:equatable/equatable.dart';

class SaleMovementFinalizationFinalizationEntity extends Equatable {
  final int? id;
  final String? name;

  const SaleMovementFinalizationFinalizationEntity({
    required this.id,
    required this.name,
  });

  @override
  List<Object?> get props => [id, name];
}
