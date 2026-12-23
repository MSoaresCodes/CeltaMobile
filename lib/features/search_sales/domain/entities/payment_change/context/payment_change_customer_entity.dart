import 'package:equatable/equatable.dart';

class PaymentChangeCustomerEntity extends Equatable {
  final int id;
  final String name;

  final bool? hasPassword;

  const PaymentChangeCustomerEntity({
    required this.id,
    required this.name,
    this.hasPassword,
  });

  @override
  List<Object?> get props => [id, name, hasPassword];
}
