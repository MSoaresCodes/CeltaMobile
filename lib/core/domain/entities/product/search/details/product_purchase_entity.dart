import 'package:equatable/equatable.dart';

class ProductPurchaseEntity extends Equatable {
  final int code;
  final String number;
  final DateTime entranceDate;
  final String supplier;
  final String fiscalCode;
  final String packing;
  final double quantity;
  const ProductPurchaseEntity({
    required this.code,
    required this.number,
    required this.entranceDate,
    required this.supplier,
    required this.fiscalCode,
    required this.packing,
    required this.quantity,
  });
  @override
  List<Object?> get props => [
    code,
    number,
    entranceDate,
    supplier,
    fiscalCode,
    packing,
    quantity,
  ];
}
