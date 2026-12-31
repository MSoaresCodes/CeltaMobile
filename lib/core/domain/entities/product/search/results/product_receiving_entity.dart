import 'package:equatable/equatable.dart';

class ProductReceivingEntity extends Equatable {
  final String? formattedProduct;
  final String? xmlReference;
  final DateTime? expirationDate;
  final double? quantity;
  const ProductReceivingEntity({
    this.formattedProduct,
    this.xmlReference,
    this.expirationDate,
    this.quantity,
  });
  @override
  List<Object?> get props => [
    formattedProduct,
    xmlReference,
    expirationDate,
    quantity,
  ];
}
