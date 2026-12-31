import 'package:equatable/equatable.dart';

class ProductInventoryEntity extends Equatable {
  final double? countedQuantity;
  const ProductInventoryEntity({this.countedQuantity});
  @override
  List<Object?> get props => [countedQuantity];
}
