import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';

abstract final class ProductSearchRequest {
  static Map _filter(ProductSearchFilterEntity? filter) => switch (filter) {
    null => const {},
    ProductBuyRequestFilterEntity buy => {
      'buyRequest': ProductBuyRequestFilterModel.fromEntity(buy).toJson(),
    },
    ProductTransferFilterEntity transfer => {
      'transfer': ProductTransferFilterModel.fromEntity(transfer).toJson(),
    },
    ProductInventoryFilterEntity inventory => {
      'inventory': ProductInventoryFilterModel.fromEntity(inventory).toJson(),
    },
    ProductReceiptFilterEntity receipt => {
      'receipt': ProductReceiptFilterModel.fromEntity(receipt).toJson(),
    },
    ProductCompetingPriceFilterEntity competing => {
      'competingPrice': ProductCompetingPriceFilterModel.fromEntity(
        competing,
      ).toJson(),
    },
  };

  static Map search(ProductSearchParams input) => {
    'routine': input.routine.code,
    ..._filter(input.filter),
    'enterpriseIds': input.enterpriseIds,
    'searchValue': input.searchValue,
    'searchType': input.searchType.code,
    'includeTotalRecords': input.includeTotalRecords,
    if (input.displayOptions case final options?)
      'card': ProductSearchDisplayOptionsModel.fromEntity(options).toJson(),
  };

  static Map details(ProductDetailsParams input) {
    final key = input.identity;
    final filter = input.filter;
    if (key.productCode == null ||
        input.routine == BsRoutine.goodsReceiving ||
        input.routine == BsRoutine.researchOfPrice ||
        (input.routine == BsRoutine.transferRequest && filter == null) ||
        (filter is ProductTransferFilterEntity &&
            filter.originCode != key.enterpriseCode)) {
      throw BsError.localized(CoreFailure.httpInvalidData);
    }
    return {
      'routine': input.routine.code,
      ..._filter(input.filter),
      ...ProductIdentityModel.fromEntity(key).toJson(),
      'lastBuyEntranceQuantity': ?input.lastBuyEntranceQuantity,
    };
  }
}
