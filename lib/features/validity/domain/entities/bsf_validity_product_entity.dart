import 'package:equatable/equatable.dart';

class BSFValidityProductEntity extends Equatable {
  final int code;
  final int productPackingCode;
  final String name;
  final String packingDescription;

  const BSFValidityProductEntity({
    required this.code,
    required this.productPackingCode,
    required this.name,
    required this.packingDescription,
  });

  @override
  List<Object?> get props => [
    code,
    productPackingCode,
    name,
    packingDescription,
  ];
}
