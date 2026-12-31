import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/app_usage/app_usage.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/core/providers/products/products.dart';
import 'package:celta_inventario/features/adjust_cost/domain/entity/entity.dart';
import 'package:celta_inventario/features/adjust_cost/domain/repository/repository.dart';
import 'package:celta_inventario/features/adjust_cost/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_cost/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../mocks/product_search_factory.dart';

class _Repository extends Mock implements IEcAdjustCostRepository {}

class _Search extends PaginatedProductSearchController {
  final ProductSummaryEntity product;
  _Search(this.product);

  @override
  ProductSearchState build(SearchProductKey key) => ProductSearchState(
    page: ProductPageEntity(
      actualPage: 2,
      recordsByPage: 30,
      hasMore: true,
      totalRecords: null,
      permissions: product.permissions,
      collection: [ProductSearchFactory.summary(), product],
    ),
  );
}

ProductSummaryEntity makeProduct({
  bool allowed = true,
  double? replacement = 0,
  double? liquid = 2,
}) => ProductSummaryEntity(
  identity: const ProductIdentityEntity(
    enterpriseCode: 12,
    productCode: 8,
    productPackingCode: 22,
  ),
  rowKey: '12:8:22',
  name: 'Rice',
  permissions: ProductSearchPermissionsEntity(canViewCosts: allowed),
  value: 3,
  replacementCost: replacement,
  liquidCost: liquid,
  eans: const ['003'],
  pendantPrintLabel: true,
);

AdjustCostParametersEntity makeParameters() => const AdjustCostParametersEntity(
  EnterpriseCode: 12,
  ProductCode: 8,
  PackingCode: 22,
  ReplacementCost: 4.1256,
  LiquidCost: 2,
  LastUnitValue: 3,
  BaseCalcIcmsSubstUnit: 0,
  ValueOfIcmsSubstUnit: 0,
  ValueOfIcmsOwnerUnit: 0,
  FiscalBaseCalcSubstitute: 0,
  ReplacementCostReal: 0,
  LiquidCostReal: 2,
  ReplacementCostFiscal: 0,
  LiquidCostFiscal: 2,
);

void main() {
  const key = SearchProductKey(12, BsRoutine.generic, Modules.adjustCost);
  final list = paginatedProductSearchControllerProvider(key);
  final selection = selectedCostProductControllerProvider(key);
  final action = confirmAdjustCostControllerProvider(12);
  final session = ProductSearchFactory.params.forPage(1);
  late _Repository repository;
  late FakeAppUsageStateController usage;
  late ProviderContainer container;
  late ProductSummaryEntity product;

  Future<void> write() => repository.adjust(
    workingUrl: session.workingUrl,
    user: session.user,
    accessKey: session.accessKey,
    parameters: makeParameters(),
  );
  Future<void> confirm() =>
      container.read(action.notifier).confirm(product, 4.1256);

  Future<void> start(
    ProductSummaryEntity row, {
    bool invalidSession = false,
  }) async {
    product = row;
    usage = FakeAppUsageStateController();
    repository = _Repository();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        list.overrideWith(() => _Search(row)),
        appUsageStateControllerProvider.overrideWith(() => usage),
        ecAdjustCostRepositoryProvider.overrideWithValue(repository),
        productSearchRequestParamsProvider().overrideWith((ref) async {
          if (invalidSession) throw Exception('Invalid session');
          return session;
        }),
      ],
    );
    addTearDown(container.dispose);
    container.listen(list, (_, _) {});
    container.listen(selection, (_, _) {});
    container.read(selection.notifier).toggle(row.rowKey);
    container.listen(action, (_, _) {});
    await container.read(action.future);
  }

  test(
    'build starts idle and confirm updates the selected packing after saving',
    () async {
      await start(makeProduct());
      expect(container.read(action), isA<AsyncData<void>>());
      final first = container.read(list).products.first;
      when(write).thenAnswer((_) async {});
      await confirm();
      verify(write).called(1);
      expect(container.read(action).hasError, isFalse);
      expect(container.read(selection), isNull);
      expect(usage.lastUsageType, UsageType.adjustCost);
      final result = container.read(list);
      expect(result.products.first, same(first));
      expect(result.products.last, makeProduct(replacement: 4.1256));
      expect(result.lastPage, 2);
      expect(result.hasMore, isTrue);
    },
  );

  test('confirm preserves the selection and cost on write failure', () async {
    await start(makeProduct());
    final error = Exception('Write failed');
    when(write).thenThrow(error);
    await confirm();
    expect(container.read(action).error, same(error));
    expect(container.read(selection), product.rowKey);
    expect(container.read(list).products.last, same(product));
    expect(usage.lastUsageType, isNull);
  });

  test('confirm skips denied, absent and sentinel costs', () async {
    for (final row in [
      makeProduct(allowed: false),
      makeProduct(replacement: null),
      makeProduct(liquid: null),
      makeProduct(replacement: -1),
      makeProduct(liquid: -1),
    ]) {
      await start(row);
      expect(row.canAdjustCost, isFalse);
      await confirm();
      verifyZeroInteractions(repository);
    }
  });

  test('confirm reports session failure without sending a write', () async {
    await start(makeProduct(), invalidSession: true);
    await confirm();
    expect(container.read(action).hasError, isTrue);
    verifyZeroInteractions(repository);
  });

  test(
    'confirm ignores duplicate submissions and does not restore cleared results',
    () async {
      await start(makeProduct());
      final pending = Completer<void>();
      final started = Completer<void>();
      when(write).thenAnswer((_) {
        started.complete();
        return pending.future;
      });
      final saving = confirm();
      await started.future;
      await confirm();
      container.read(list.notifier).clear();
      pending.complete();
      await saving;
      verify(write).called(1);
      expect(container.read(list).products, isEmpty);
    },
  );
}
