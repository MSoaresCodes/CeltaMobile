import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class SaleRequestQuantityChange extends Equatable {
  final BSFProductItemEntity item;
  final double quantity;
  final bool addToExistingQuantity;
  const SaleRequestQuantityChange({
    required this.item,
    required this.quantity,
    required this.addToExistingQuantity,
  });
  @override
  List<Object?> get props => [item, quantity, addToExistingQuantity];
}
