import 'package:equatable/equatable.dart';
import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart';

class SaleRequestResolvedPrice extends Equatable {
  final SaleRequestPriceSource source;
  final double? unitPrice;
  final int? priceTypeCode;
  final int? minimumQuantity;
  const SaleRequestResolvedPrice({
    required this.source,
    required this.unitPrice,
    required this.priceTypeCode,
    required this.minimumQuantity,
  });
  @override
  List<Object?> get props => [
    source,
    unitPrice,
    priceTypeCode,
    minimumQuantity,
  ];
}
