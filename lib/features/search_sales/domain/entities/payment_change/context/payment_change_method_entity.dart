import 'package:equatable/equatable.dart';

class PaymentChangeMethodEntity extends Equatable {
  final int id;
  final String description;
  final String action;
  final String? formType;

  const PaymentChangeMethodEntity({
    required this.id,
    required this.description,
    required this.action,
    this.formType,
  });

  @override
  List<Object?> get props => [id, description, action, formType];
}
