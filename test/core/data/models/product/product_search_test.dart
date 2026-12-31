import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../mocks/product_search_factory.dart';

void main() {
  test('packing code, unit and numeric quantity round trip separately', () {
    for (final quantity in [1, 0.1255, 0, null]) {
      final json = ProductSummaryModel.fromEntity(
        ProductSearchFactory.summary(),
      ).toJson();
      final summary = ProductSummaryModel.fromJson({
        ...json,
        'packingCode': '001',
        'packing': 'KG',
        'packingQuantity': quantity,
      }).toEntity().copyWith(pendantPrintLabel: true);
      final result = ProductSummaryModel.fromEntity(summary).toJson();
      expect(result['packingCode'], '001');
      expect(result['packing'], 'KG');
      expect(result['packingQuantity'], quantity);
    }
  });
  test('inventory and receipt select their own scope and routine', () {
    final inventory = ProductSearchRequest.search(
      const ProductSearchParams(
        enterpriseIds: [11],
        searchValue: 'A',
        filter: ProductInventoryFilterEntity(processCode: 1, countingCode: 2),
      ),
    );
    expect(inventory['enterpriseIds'], [11]);
    expect(inventory['routine'], 0);
    expect(inventory['inventory'], {'processCode': 1, 'countingCode': 2});
    final receipt = ProductSearchRequest.search(
      const ProductSearchParams(
        enterpriseIds: [11],
        searchValue: '',
        filter: ProductReceiptFilterEntity(documentCode: 9),
        searchType: SearchType.allProductsFromGR,
      ),
    );
    expect(receipt['routine'], 6);
    expect(receipt['searchType'], 19);
    expect(receipt['receipt'], {'documentCode': 9});
  });
  test(
    'details retain the purchase or transfer context without search fields',
    () {
      const transfer = ProductSearchParams(
        enterpriseIds: [12],
        searchValue: 'A',
        filter: ProductTransferFilterEntity(
          originCode: 12,
          destinationCode: 13,
          requestTypeCode: 5,
        ),
      );
      const purchase = ProductSearchParams(
        enterpriseIds: [12],
        searchValue: 'A',
        filter: ProductBuyRequestFilterEntity(
          requestTypeCode: 3,
          supplierCode: 4,
        ),
      );
      final selected = ProductSearchFactory.summary();
      expect(ProductSearchRequest.search(transfer)['routine'], 3);
      expect(
        ProductSearchRequest.details(
          ProductDetailsParams.fromSelection(transfer, selected),
        ),
        {
          'routine': 3,
          'enterpriseCode': 12,
          'productCode': 8,
          'productPackingCode': 21,
          'transfer': {
            'originCode': 12,
            'destinationCode': 13,
            'requestTypeCode': 5,
          },
        },
      );
      expect(ProductSearchRequest.search(purchase)['routine'], 2);
      expect(
        ProductSearchRequest.details(
          ProductDetailsParams.fromSelection(purchase, selected),
        )['buyRequest'],
        {'requestTypeCode': 3, 'supplierCode': 4},
      );
    },
  );
  test(
    'general search carries no filter and preserves the selected routine',
    () {
      const search = ProductSearchParams(
        enterpriseIds: [12],
        searchValue: 'A',
        routine: BsRoutine.saleRequest,
      );
      expect(ProductSearchRequest.search(search), {
        'routine': 1,
        'enterpriseIds': [12],
        'searchValue': 'A',
        'searchType': 0,
        'includeTotalRecords': false,
      });
      expect(
        ProductDetailsParams.fromSelection(
          search,
          ProductSearchFactory.summary(),
        ).filter,
        isNull,
      );
    },
  );
  test('search-only filters cannot be forwarded to details', () {
    const search = ProductSearchParams(
      enterpriseIds: [12],
      searchValue: '',
      filter: ProductReceiptFilterEntity(documentCode: 9),
    );
    expect(
      () => ProductDetailsParams.fromSelection(
        search,
        ProductSearchFactory.summary(),
      ),
      throwsA(
        isA<BsError>().having(
          (error) => error.failure,
          'failure',
          CoreFailure.invalidState,
        ),
      ),
    );
  });
  test('a filter determines the routine even when a fallback is provided', () {
    const search = ProductSearchParams(
      enterpriseIds: [12],
      searchValue: '',
      routine: BsRoutine.saleRequest,
      filter: ProductReceiptFilterEntity(documentCode: 9),
    );
    expect(ProductSearchRequest.search(search)['routine'], 6);
  });
  test('research preserves all competitor filters', () {
    final body = ProductSearchRequest.search(
      const ProductSearchParams(
        enterpriseIds: [12],
        searchValue: 'A',
        filter: ProductCompetingPriceFilterEntity(
          researchOfPriceCode: 1,
          concurrentCode: 2,
          onlyAssociated: true,
          informedPrices: SearchProductCompetingPriceType.notInformedPrices,
        ),
      ),
    );
    expect(body['routine'], 7);
    expect(body['competingPrice'], {
      'researchOfPriceCode': 1,
      'concurrentCode': 2,
      'onlyAssociated': true,
      'informedPrices': 2,
    });
  });
  test('fromSelection rejects a selection from another enterprise', () {
    const other = ProductSearchParams(enterpriseIds: [15], searchValue: '');
    expect(
      () => ProductDetailsParams.fromSelection(
        other,
        ProductSearchFactory.summary(),
      ),
      throwsA(
        isA<BsError>().having(
          (error) => error.failure,
          'failure',
          CoreFailure.invalidState,
        ),
      ),
    );
  });
  test('detail prices preserve omitted fields and explicit zero values', () {
    ProductDetailsModel parse(bool allow) => ProductDetailsModel.fromJson({
      ...ProductSearchFactory.details().toJson(),
      'permissions': {'canViewPrices': true, 'canViewCosts': allow},
      'priceTypes': [
        {
          'priceTypeCode': 1,
          'name': 'Retail',
          'allowsOffer': true,
          'salePrice': 0,
          'offerPrice': 1,
          'effectiveMinimumQuantity': 1,
          if (allow) 'minimumPrice': 0,
          if (allow) 'suggestionPrice': 2.5,
          'isAllowedToUser': true,
        },
      ],
    });
    expect(parse(false).priceTypes!.single.minimumPrice, isNull);
    expect(parse(false).priceTypes!.single.suggestionPrice, isNull);
    expect(parse(true).priceTypes!.single.minimumPrice, 0);
    expect(parse(true).priceTypes!.single.suggestionPrice, 2.5);
    expect(
      ProductDetailsModel.fromJson(parse(true).toJson()).toEntity(),
      parse(true).toEntity(),
    );
  });
  test('empty detail availability prevents a detail request', () {
    final json = ProductSummaryModel.fromEntity(
      ProductSearchFactory.summary(),
    ).toJson();
    final summary = ProductSummaryModel.fromJson({
      ...json,
      'eligibleDetails': const {},
    });
    expect(summary.eligibleDetails!.hasAny, isFalse);
    const request = ProductSearchFactory.searchParams;
    expect(
      () => ProductDetailsParams.fromSelection(request, summary),
      throwsA(
        isA<BsError>().having(
          (error) => error.failure,
          'failure',
          CoreFailure.httpForbidden,
        ),
      ),
    );
  });

  test('page retains zero totals and accepts empty collections', () {
    final page = ProductPageModel.fromJson(const {
      'actualPage': 1,
      'recordsByPage': 30,
      'hasMore': false,
      'totalRecords': 0,
      'collection': [],
    });
    expect(page.totalRecords, 0);
    expect(page.collection, isEmpty);
  });
  test(
    'summary preserves inventory, receipt, competitor and adjustment fields',
    () {
      final base = ProductSummaryModel.fromEntity(
        ProductSearchFactory.summary(),
      ).toJson();
      ProductSummaryEntity parse(Map extra) =>
          ProductSummaryModel.fromJson({...base, ...extra});
      final counted = parse({
        'productCode': null,
        'inventory': {'countedQuantity': 0},
        'packingCode': '0003',
      });
      expect(counted.identity.productPackingCode, 21);
      expect(counted.packingCode, '0003');
      expect(counted.inventory!.countedQuantity, 0);
      final receipt = parse({
        'goodsReceiving': {
          'formattedProduct': 'UN',
          'quantity': 0,
          'xmlReference': 'x',
          'expirationDate': '2026-12-30',
        },
      });
      expect(receipt.goodsReceiving!.expirationDate, DateTime(2026, 12, 30));
      expect(receipt.goodsReceiving!.quantity, 0);
      final competitor = parse({
        'competingPrices': {
          'researchOfPriceCode': 7,
          'concurrentCode': 8,
          'priceWhole': 4.5,
          'offerRetail': 0,
        },
      });
      expect(competitor.competingPrices!.priceWhole, 4.5);
      expect(competitor.competingPrices!.offerRetail, 0);
      expect(competitor.wholePracticedPrice, isNull);
      expect(competitor.retailPracticedPrice, 0);
      final adjusted = parse({
        'adjustment': {'inClass': false, 'classCode': 4},
        'actionPrices': [
          {
            'priceTypeCode': 1,
            'salePrice': 0,
            'offerPrice': 1,
            'name': 'Retail',
            'allowsOffer': true,
            'effectiveMinimumQuantity': 1,
          },
        ],
      });
      expect(adjusted.adjustment!.classCode, 4);
      expect(adjusted.adjustment!.inClass, false);
      expect(adjusted.actionPrices!.single.salePrice, 0);
      expect(
        ProductActionPriceModel.fromEntity(
          adjusted.actionPrices!.single,
        ).toJson(),
        isNot(contains('suggestionPrice')),
      );
      expect(adjusted.competingPrices, isNull);
    },
  );
  test(
    'details round trip nested numeric sections without inventing missing values',
    () {
      final detail = ProductDetailsModel.fromJson({
        ...ProductSearchFactory.details().toJson(),
        'permissions': const {
          'canViewCosts': true,
          'canViewPrices': true,
          'canViewMargins': true,
          'canViewAddresses': true,
          'canViewPurchaseHistory': true,
          'canViewStocks': true,
        },
        'prices': const {'retailPracticedPrice': 0, 'eCommerceSalePrice': 10},
        'margins': const {'retailMargin': 0},
        'costs': const {'replacementCost': 0, 'liquidCost': 1.25},
        'stocks': const [
          {
            'enterpriseCode': 12,
            'enterprise': 'A',
            'stockName': 'B',
            'stockQuantity': 0,
          },
        ],
        'stockByEnterpriseAssociateds': const [
          {
            'enterprise': 'B',
            'stockBalanceForSale': 0,
            'storageAreaAddress': ['Shelf'],
          },
        ],
        'lastBuyEntrances': const [
          {
            'code': 1,
            'number': '1',
            'supplier': 'B',
            'entranceDate': '2026-12-30',
            'fiscalCode': '1',
            'packing': 'UN',
            'quantity': 0,
          },
        ],
      });
      expect(detail.costs!.replacementCost, 0);
      expect(detail.costs!.operationalCost, isNull);
      expect(detail.prices!.eCommerceSalePrice, 10);
      expect(detail.margins!.retailMargin, 0);
      expect(detail.stocks!.single.stockQuantity, 0);
      expect(detail.lastBuyEntrances!.single.quantity, 0);
      expect(
        ProductDetailsModel.fromJson(detail.toJson()).toEntity(),
        detail.toEntity(),
      );
    },
  );
  test('denied or absent detail sections stay null', () {
    final detail = ProductDetailsModel.fromJson({
      ...ProductSearchFactory.details().toJson(),
    });
    expect(detail.costs, isNull);
    expect(detail.margins, isNull);
    expect(detail.lastBuyEntrances, isNull);
    expect(detail.prices, isNull);
  });
}
