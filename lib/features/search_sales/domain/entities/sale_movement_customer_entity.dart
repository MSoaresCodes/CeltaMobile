import 'package:equatable/equatable.dart';

class SaleMovementCustomerEntity extends Equatable {
  final int? saleMovementId;
  final int? id;
  final String? name;
  final String? cpfCnpj;

  const SaleMovementCustomerEntity({
    required this.saleMovementId,
    required this.id,
    required this.name,
    required this.cpfCnpj,
  });

  @override
  List<Object?> get props => [saleMovementId, id, name, cpfCnpj];
}
