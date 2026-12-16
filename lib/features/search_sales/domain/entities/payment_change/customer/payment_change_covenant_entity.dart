import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeCovenantEntity extends Equatable {
  final int id;
  final String name;
  final List<PaymentChangeInstallmentLimitEntity> installmentLimits;

  PaymentChangeCovenantEntity({
    required this.id,
    required this.name,
    required List<PaymentChangeInstallmentLimitEntity> installmentLimits,
  }) : installmentLimits = List.unmodifiable(installmentLimits);

  @override
  List<Object?> get props => [id, name, installmentLimits];
}
