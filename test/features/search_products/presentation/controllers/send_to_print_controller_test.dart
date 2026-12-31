import 'dart:async';
import 'package:celta_inventario/core/providers/products/products.dart';
import '../../../../mocks/product_search_factory.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/app_usage/app_usage.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/features/search_products/domain/repositories/repositories.dart';
import 'package:celta_inventario/features/search_products/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_products/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

class MockSoapSendToPrintRepository extends Mock
    implements ISoapSendToPrintRepository {}

class _Search extends PaginatedProductSearchController {
  @override
  ProductSearchState build(SearchProductKey key) => ProductSearchState(
    criteria: ProductSearchFactory.searchParams,
    page: ProductPageEntity(
      actualPage: 2,
      recordsByPage: 30,
      hasMore: true,
      totalRecords: null,
      permissions: ProductSearchFactory.access,
      collection: [
        ProductSearchFactory.summary().copyWith(pendantPrintLabel: false),
      ],
    ),
  );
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
    repo = MockSoapSendToPrintRepository();
    usage = FakeAppUsageStateController();
    container = ProviderContainer(
      overrides: [
        appUsageStateControllerProvider.overrideWith(() => usage),
        soapSendToPrintRepositoryProvider.overrideWithValue(repo),
        productSearchRequestParamsProvider().overrideWith(
          (ref) async => session,
        ),
        list.overrideWith(_Search.new),
      ],
    );
    addTearDown(container.dispose);
    container.listen(list, (_, _) {});
    container.listen(action, (_, _) {});
    await container.read(action.future);
  });

  test(
    'marks and unmarks the selected packing without losing page data',
    () async {
      for (final value in [true, false]) {
        when(() => write(value)).thenAnswer((_) async {});
        await send();
        verify(() => write(value)).called(1);
        final result = container.read(list);
        expect(
          result.products.single,
          ProductSearchFactory.summary().copyWith(pendantPrintLabel: value),
        );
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
