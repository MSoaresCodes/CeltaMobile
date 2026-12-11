import 'package:equatable/equatable.dart';

class BSFPriceTableEntity extends Equatable {
  const BSFPriceTableEntity({
    required this.code,
    required this.name,
    required this.allowsOffer,
    required this.minimumQuantity,
    required this.userCanChange,
  });

  final int code;
  final String name;
  final bool allowsOffer;
  final num minimumQuantity;
  final bool userCanChange;

  @override
  List<Object> get props => [
    code,
    name,
    allowsOffer,
    minimumQuantity,
    userCanChange,
  ];
}
