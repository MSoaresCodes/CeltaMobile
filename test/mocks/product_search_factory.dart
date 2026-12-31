import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/data/models/models.dart';

abstract final class ProductSearchFactory {
  static const params = EcRequestParams(
    workingUrl: 'https://example.test',
    user: 'operator',
    accessKey: 'test',
    crossIdentity: 'á\n',
    actualPage: 2,
    recordsByPage: 30,
  );
  static const searchParams = ProductSearchParams(
    enterpriseIds: [11, 12],
    searchValue: '2012345678901',
    searchType: SearchType.ean,
  );
  static ProductSearchParams labelSearch(SearchType type) =>
      ProductSearchParams(
        enterpriseIds: const [12],
        routine: BsRoutine.priceConference,
        searchType: type,
        searchValue: type == SearchType.ean ? '002' : '21',
      );

  static ProductDetailsParams detailsParams() =>
      ProductDetailsParams.fromSelection(
        searchParams,
        summary(),
        lastBuyEntranceQuantity: 0,
      );
  static const access = ProductSearchPermissionsEntity(
    canViewPrices: true,
    canViewStocks: true,
  );
  static const identity = ProductIdentityEntity(
    enterpriseCode: 12,
    productCode: 8,
    productPackingCode: 21,
  );
  static ProductSummaryEntity summary() => const ProductSummaryEntity(
    rowKey: '12:8:21',
    identity: identity,
    name: 'Rice',
    eans: ['001', '002'],
    retailPracticedPrice: 0,
    permissions: access,
    eligibleDetails: ProductDetailAvailabilityEntity(prices: true),
    currentStock: 0,
  );
  static ProductPageModel page() => ProductPageModel.fromEntity(
    ProductPageEntity(
      actualPage: 2,
      recordsByPage: 30,
      totalRecords: null,
      hasMore: true,
      permissions: null,
      collection: [summary()],
    ),
  );
  static ProductDetailsModel details() => ProductDetailsModel.fromEntity(
    const ProductDetailsEntity(identity: identity, permissions: access),
  );
}
