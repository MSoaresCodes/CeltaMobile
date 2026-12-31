import 'dart:async';
import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:celta_inventario/core/presentation/controllers/app_usage/app_usage.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/core/providers/products/products.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:celta_inventario/core/domain/repositories/products/products.dart';
import 'package:mocktail/mocktail.dart';
import 'mocks.dart';
import 'product_search_factory.dart';

class ProductSearchHarness extends Mock implements ILoadProductsRepository {
  static const key = SearchProductKey(
    12,
    BsRoutine.generic,
    Modules.searchProducts,
  );
  static const query = ProductSearchFactory.searchParams;
  static const other = ProductSearchParams(
    enterpriseIds: [11],
    searchValue: 'other',
  );
  final usage = FakeAppUsageStateController();
  final pages = <Completer<ProductPageEntity>>[];
  final details = <Completer<ProductDetailsEntity>>[];
  final numbers = <int>[];
  final list = paginatedProductSearchControllerProvider(key);
  final info = productDetailsControllerProvider(
    key,
    ProductSearchFactory.summary().rowKey,
  );
  late final ProviderContainer container;
  ProductSearchHarness() {
    container = ProviderContainer(
      overrides: [
        appUsageStateControllerProvider.overrideWith(() => usage),
        loadProductsRepositoryProvider.overrideWithValue(this),
        productSearchRequestParamsProvider().overrideWith(
          (ref) async => ProductSearchFactory.params.forPage(1),
        ),
      ],
    );
    container.listen(list, (_, _) {});
  }
  PaginatedProductSearchController get controller =>
      container.read(list.notifier);
  ProductSearchState get state => container.read(list);
  ProductDetailsController get dialog => container.read(info.notifier);
  AsyncValue<ProductDetailsEntity?> get result => container.read(info);
  Future<void> tick() async {
    await Future<void>.delayed(Duration.zero);
    await container.pump();
  }

  @override
  Future<ProductPageEntity> search({
    required EcRequestParams params,
    required ProductSearchParams searchParams,
    CancelToken? cancelToken,
  }) {
    numbers.add(params.actualPage);
    pages.add(Completer<ProductPageEntity>());
    return pages.last.future;
  }

  @override
  Future<ProductDetailsEntity> loadDetails({
    required EcRequestParams params,
    required ProductDetailsParams detailsParams,
    CancelToken? cancelToken,
  }) {
    expect(
      detailsParams,
      ProductDetailsParams.fromSelection(query, ProductSearchFactory.summary()),
    );
    details.add(Completer<ProductDetailsEntity>());
    return details.last.future;
  }

  ProductSummaryEntity row({
    String key = '12:8:21',
    double price = 0,
    bool denied = false,
  }) => ProductSummaryEntity(
    identity: ProductSearchFactory.identity,
    rowKey: key,
    name: 'Rice',
    permissions: denied
        ? const ProductSearchPermissionsEntity()
        : ProductSearchFactory.access,
    retailPracticedPrice: denied ? null : price,
    eligibleDetails: denied
        ? null
        : ProductSearchFactory.summary().eligibleDetails,
  );
  ProductPageEntity page({
    int number = 1,
    bool more = false,
    int? total,
    ProductSearchPermissionsEntity? permissions,
    List<ProductSummaryEntity>? rows,
  }) => ProductPageEntity(
    actualPage: number,
    recordsByPage: 30,
    hasMore: more,
    totalRecords: total,
    permissions: permissions,
    collection: rows ?? [row()],
  );
  Future<void> start({bool more = false}) async {
    final pending = controller.search(query);
    await tick();
    pages.last.complete(page(more: more));
    await pending;
  }
}
