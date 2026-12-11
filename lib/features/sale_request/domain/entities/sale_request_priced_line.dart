import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class SaleRequestPricedLine extends Equatable {
  final BSFProductItemEntity item;
  final SaleRequestResolvedPrice price;
  const SaleRequestPricedLine({required this.item, required this.price});
  @override
  List<Object?> get props => [item, price];
}
