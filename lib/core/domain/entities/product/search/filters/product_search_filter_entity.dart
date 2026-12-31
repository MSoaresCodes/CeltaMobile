import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

part 'product_buy_request_filter_entity.dart';
part 'product_competing_price_filter_entity.dart';
part 'product_details_filter_entity.dart';
part 'product_inventory_filter_entity.dart';
part 'product_receipt_filter_entity.dart';
part 'product_transfer_filter_entity.dart';

sealed class ProductSearchFilterEntity extends Equatable {
  const ProductSearchFilterEntity();

  BsRoutine get routine => switch (this) {
    ProductBuyRequestFilterEntity() => BsRoutine.buyRequest,
    ProductTransferFilterEntity() => BsRoutine.transferRequest,
    ProductInventoryFilterEntity() => BsRoutine.generic,
    ProductReceiptFilterEntity() => BsRoutine.goodsReceiving,
    ProductCompetingPriceFilterEntity() => BsRoutine.researchOfPrice,
  };
}
