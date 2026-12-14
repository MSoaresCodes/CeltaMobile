import 'package:equatable/equatable.dart';

class SaleMovementSellerEntity extends Equatable {
  final int? id;
  final String? personalizedCode;
  final String? name;

  const SaleMovementSellerEntity({
    required this.id,
    required this.personalizedCode,
    required this.name,
  });

  @override
  List<Object?> get props => [id, personalizedCode, name];
}
