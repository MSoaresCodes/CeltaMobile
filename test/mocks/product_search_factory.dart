import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/data/models/models.dart';

abstract final class ProductSearchFactory {
  static ProductSummaryEntity salePacking(int code) => ProductSummaryEntity(
    rowKey: '12:8:$code',
    identity: ProductIdentityEntity(
      enterpriseCode: 12,
      productCode: 8,
      productPackingCode: code,
    ),
    permissions: access,
    name: 'Rice',
    plu: 'sku-$code',
    eans: const ['001', '002'],
    packing: 'KG',
    packingQuantity: 0.5,
    retailPracticedPrice: 100,
    wholePracticedPrice: 90,
    minimumWholeQuantity: 3,
    classCode: 30,
    actionPrices: const [
      ProductActionPriceEntity(
        priceTypeCode: 1,
        name: 'Retail',
        allowsOffer: true,
        salePrice: 100,
        offerPrice: 0,
        effectiveMinimumQuantity: 1,
      ),
      ProductActionPriceEntity(
        priceTypeCode: 10,
        name: 'Class',
        allowsOffer: true,
        salePrice: 80,
        offerPrice: 0,
        effectiveMinimumQuantity: 50,
        classMinimumQuantity: 2,
      ),
    ],
  );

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
