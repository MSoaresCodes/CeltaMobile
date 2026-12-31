import 'dart:async';

import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/app_usage/app_usage.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/core/providers/http/http.dart';
import 'package:celta_inventario/core/providers/products/products.dart';
import 'package:celta_inventario/features/search_products/domain/repositories/repositories.dart';
import 'package:celta_inventario/features/search_products/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_products/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../mocks/product_search_factory.dart';

class MockSoapSendToPrintRepository extends Mock
    implements ISoapSendToPrintRepository {}

class _LabelSearchHttp extends Mock implements HttpClient {
  final requests = <Map>[];

  @override
  Future<Map> request({
    required String url,
    required String method,
    dynamic body,
    Map? headers,
    bool? addDefaultHeaders,
    bool? decodeBody,
    CancelToken? cancelToken,
  }) async {
    expect(url, 'https://example.test/api/Products/search');
    expect(method, 'post');
    expect(headers, ProductSearchFactory.params.forPage(1).toHeaders());
    requests.add(body);
    final page = ProductSearchFactory.page().toJson();
    final row = (page['collection'] as List).single as Map;
    return {
      ...page,
      'actualPage': body['ActualPage'],
      'hasMore': body['searchType'] == 0,
      if (body['searchType'] == 0 && body['ActualPage'] == 1)
        'collection': [
          {
            ...row,
            'productPackingCode': 22,
            'rowKey': '12:8:22',
            'eaNs': ['003'],
          },
        ],
    };
  }
}

void main() {
  const key = SearchProductKey(
    12,
    BsRoutine.priceConference,
    Modules.searchProducts,
  );
  final list = paginatedProductSearchControllerProvider(key);
  final action = sendToPrintControllerProvider(
    key,
    ProductSearchFactory.summary().rowKey,
  );
  final session = ProductSearchFactory.params.forPage(1);
  late ProviderContainer container;
  late _LabelSearchHttp http;
  late MockSoapSendToPrintRepository repo;
  late FakeAppUsageStateController usage;
  Future<void> write(bool value) => repo.send(
    workingUrl: session.workingUrl,
    crossIdentity: session.crossIdentity!,
    enterpriseCode: 12,
    productPackingCode: 21,
    newValue: value,
  );
  Future<void> send() => container.read(action.notifier).send();

  setUp(() async {
    http = _LabelSearchHttp();
    repo = MockSoapSendToPrintRepository();
    usage = FakeAppUsageStateController();
    container = ProviderContainer(
      overrides: [
        appUsageStateControllerProvider.overrideWith(() => usage),
        soapSendToPrintRepositoryProvider.overrideWithValue(repo),
        productSearchRequestParamsProvider().overrideWith(
          (ref) async => session,
        ),
        httpClientProvider.overrideWithValue(http),
      ],
    );
    addTearDown(container.dispose);
    container.listen(list, (_, _) {});
    container.listen(action, (_, _) {});
    await container.read(action.future);
    await container
        .read(list.notifier)
        .search(ProductSearchFactory.labelSearch(SearchType.ean));
    expect(container.read(list).error, isNull);
  });

  test(
    'send marks a missing flag after scanning an alternate EAN or selecting the exact packing',
    () async {
      for (final type in [SearchType.ean, SearchType.exactProductPackingCode]) {
        if (type == SearchType.exactProductPackingCode) {
          await container
              .read(list.notifier)
              .search(ProductSearchFactory.labelSearch(type));
        }
        expect(http.requests.last, {
          'ActualPage': 1,
          'RecordsByPage': 30,
          'routine': 4,
          'enterpriseIds': [12],
          'searchType': type == SearchType.ean ? 4 : 13,
          'searchValue': type == SearchType.ean ? '002' : '21',
          'includeTotalRecords': false,
        });
        final selected = container.read(list).singleMatch!;
        expect(selected.pendantPrintLabel, isNull);
        expect(selected.identity.productPackingCode, 21);
        when(() => write(true)).thenAnswer((_) async {});
        await send();
        verify(() => write(true)).called(1);
        expect(
          container.read(list).singleMatch,
          selected.copyWith(pendantPrintLabel: true),
        );
      }
      expect(http.requests, hasLength(2));
      verifyNoMoreInteractions(repo);
    },
  );

  test(
    'marks and unmarks the selected packing without losing page data',
    () async {
      final controller = container.read(list.notifier);
      await controller.search(
        ProductSearchFactory.labelSearch(SearchType.dynamic),
      );
      final other = container.read(list).products.single;
      expect(other.identity.productPackingCode, 22);
      await controller.nextPage();
      for (final value in [true, false]) {
        when(() => write(value)).thenAnswer((_) async {});
        await send();
        verify(() => write(value)).called(1);
        final result = container.read(list);
        expect(
          result.products.last,
          ProductSearchFactory.summary().copyWith(pendantPrintLabel: value),
        );
        expect(result.products.first, same(other));
        expect(result.lastPage, 2);
        expect(result.hasMore, isTrue);
        expect(usage.lastUsageType, UsageType.sendToPrint);
      }
    },
  );
  test('failed write leaves the product unchanged', () async {
    final before = container.read(list);
    final error = Exception();
    when(() => write(true)).thenThrow(error);
    await send();
    expect(container.read(action).error, same(error));
    expect(container.read(list), same(before));
  });
  test('ignores duplicate taps and does not restore cleared results', () async {
    final pending = Completer<void>();
    when(() => write(true)).thenAnswer((_) => pending.future);
    final first = send();
    await send();
    container.read(list.notifier).clear();
    pending.complete();
    await first;
    verify(() => write(true)).called(1);
    expect(container.read(list).products, isEmpty);
  });
  test('skips writes for missing rows', () async {
    container.read(list.notifier).clear();
    await send();
    verifyNever(() => write(true));
  });
}
