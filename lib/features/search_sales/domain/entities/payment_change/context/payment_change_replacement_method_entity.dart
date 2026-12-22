import 'package:equatable/equatable.dart';

class PaymentChangeReplacementMethodEntity extends Equatable {
  final int id;
  final String description;

  const PaymentChangeReplacementMethodEntity({
    required this.id,
    required this.description,
  });

  @override
  List<Object?> get props => [id, description];
}
