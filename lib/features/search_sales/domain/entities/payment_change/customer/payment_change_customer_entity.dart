import 'package:equatable/equatable.dart';

class PaymentChangeCustomerEntity extends Equatable {
  final int id;
  final String name;

  const PaymentChangeCustomerEntity({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
