import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeFailureEntity extends Equatable {
  final PaymentChangeFailureCode code;
  final PaymentChangeBlockReason? reason;

  const PaymentChangeFailureEntity({required this.code, this.reason});

  @override
  List<Object?> get props => [code, reason];
}
