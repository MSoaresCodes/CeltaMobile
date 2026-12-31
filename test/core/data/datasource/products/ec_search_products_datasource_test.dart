import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'dart:convert';
import 'package:celta_inventario/core/domain/entities/entities.dart';

import 'package:celta_inventario/core/data/datasource/products/products.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../../../../mocks/product_search_factory.dart';

import '../../../../mocks/mocks.dart';

void main() {
  const params = ProductSearchFactory.params;
  const searchParams = ProductSearchFactory.searchParams;
  final detailsParams = ProductSearchFactory.detailsParams();
  late HttpClientSpy http;
  late EcSearchProductsDatasource source;
  setUp(() {
    http = HttpClientSpy();
    source = EcSearchProductsDatasource(http);
  });
  Future<dynamic> searchCall() => http.request(
    url: 'https://example.test/api/Products/search',
    method: 'post',
    headers: {
      'user': 'operator',
      'accessKey': 'test',
      'crossIdentity': base64Encode(utf8.encode('á\n')),
    },
    body: {
      'ActualPage': 2,
      'RecordsByPage': 30,
      'routine': 0,
      'enterpriseIds': [11, 12],
      'searchValue': '2012345678901',
      'searchType': 4,
      'includeTotalRecords': false,
    },
  );
  Future<dynamic> detailsCall() => http.request(
    url: 'https://example.test/api/Products/details',
    method: 'post',
    headers: params.toHeaders(),
    body: {
      'ActualPage': 2,
      'RecordsByPage': 30,
      'routine': 0,
      'enterpriseCode': 12,
      'productCode': 8,
      'productPackingCode': 21,
      'lastBuyEntranceQuantity': 0,
    },
  );

  test(
    'search keeps the original barcode and never requests details',
    () async {
      final page = ProductSearchFactory.page();
      when(searchCall).thenAnswer((_) async => jsonEncode(page.toJson()));
      final result = await source.search(
        params: params,
        searchParams: searchParams,
      );
      expect(result.toEntity(), page.toEntity());
      verify(searchCall).called(1);
      verifyNoMoreInteractions(http);
    },
  );
  test('search propagates a failed request once', () async {
    when(searchCall).thenThrow(StateError('offline'));
    await expectLater(
      source.search(params: params, searchParams: searchParams),
      throwsStateError,
    );
    verify(searchCall).called(1);
    verifyNoMoreInteractions(http);
  });
  test(
    'loadDetails uses the selected enterprise and preserves zero history',
    () async {
      final details = ProductSearchFactory.details();
      when(detailsCall).thenAnswer((_) async => details.toJson());
      final result = await source.loadDetails(
        params: params,
        detailsParams: detailsParams,
      );
      expect(result.toEntity(), details.toEntity());
      verify(detailsCall).called(1);
      verifyNoMoreInteractions(http);
    },
  );
  test('loadDetails rejects a non-object response', () async {
    when(detailsCall).thenAnswer((_) async => const []);
    await expectLater(
      source.loadDetails(params: params, detailsParams: detailsParams),
      throwsA(
        isA<BsError>().having(
          (error) => error.failure,
          'failure',
          CoreFailure.invalidResponseStructure,
        ),
      ),
    );
  });
  test('loadDetails rejects an incomplete identity before sending', () async {
    const invalid = ProductDetailsParams(
      identity: ProductIdentityEntity(
        enterpriseCode: 11,
        productPackingCode: 21,
      ),
      routine: BsRoutine.generic,
    );
    await expectLater(
      source.loadDetails(params: params, detailsParams: invalid),
      throwsA(
        isA<BsError>().having(
          (error) => error.failure,
          'failure',
          CoreFailure.httpInvalidData,
        ),
      ),
    );
    verifyNoMoreInteractions(http);
  });
}
