import 'package:equatable/equatable.dart';

class PaymentChangeMethodEntity extends Equatable {
  final int id;
  final String description;
  final String action;

  const PaymentChangeMethodEntity({
    required this.id,
    required this.description,
    required this.action,
  });

  @override
  List<Object?> get props => [id, description, action];
}
