import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/repositories/repositories.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../data/sale_movement_test_factory.dart';

class SaleDetailsRepositoryMock extends Mock
    implements IEcSaleMovementRepository {}

void main() {
  final params = SaleMovementTestFactory.makeRequestParams();
  final query = SaleMovementTestFactory.makeDetailsQuery(movementId: 18);
  final legacy = SaleMovementTestFactory.makeDetailsQuery();
  final sale = SaleMovementTestFactory.makeDetailsItem();
  final other = SaleMovementTestFactory.makeDetailsItem(id: 17);
  late SaleDetailsRepositoryMock repository;
  late ProviderContainer container;

  setUp(() {
    repository = SaleDetailsRepositoryMock();
    container = ProviderContainer.test(
      overrides: [
        ecRequestParamsProvider().overrideWith((ref) => params),
        ecSaleMovementRepositoryProvider.overrideWithValue(repository),
      ],
    );
  });

  Future<SaleMovementItemEntity?> lookup(
    SaleMovementQuery request,
    List<SaleMovementItemEntity> items, {
    int? totalRecords,
  }) {
    final page = SaleMovementTestFactory.makeDetailsPage(
      items,
      totalRecords: totalRecords,
    );
    when(
      () => repository.search(params, request),
    ).thenAnswer((_) async => page);
    return container.read(saleMovementDetailsProvider(request).future);
  }

  test(
    'details matches enterprise and movement among duplicate coupons',
    () async {
      final foreign = SaleMovementTestFactory.makeDetailsItem(enterpriseId: 4);
      expect(await lookup(query, [other, foreign, sale]), same(sale));
      verify(() => repository.search(params, query)).called(1);
    },
  );

  for (final (description, items) in [
    ('empty results', <SaleMovementItemEntity>[]),
    ('missing movement', [SaleMovementTestFactory.makeDetailsItem(id: null)]),
    (
      'missing enterprise',
      [SaleMovementTestFactory.makeDetailsItem(enterpriseId: null)],
    ),
    (
      'another enterprise',
      [SaleMovementTestFactory.makeDetailsItem(enterpriseId: 4)],
    ),
    ('duplicate identities', [sale, sale]),
  ]) {
    test('details rejects $description for exact and legacy links', () async {
      expect(await lookup(query, items), isNull);
      expect(await lookup(legacy, items), isNull);
    });
  }

  test('details never falls back to a different movement', () async {
    expect(await lookup(query, [other]), isNull);
  });

  test('details asserts that the caller supplied a details query', () async {
    final daily = SaleMovementTestFactory.makeDailyQuery();
    await expectLater(
      container.read(saleMovementDetailsProvider(daily).future),
      throwsA(isA<AssertionError>()),
    );
    verifyZeroInteractions(repository);
  });
  test('details resolves a single identified sale for a legacy link', () async {
    expect(await lookup(legacy, [sale]), same(sale));
  });

  test('details rejects ambiguous legacy coupons', () async {
    expect(await lookup(legacy, [other, sale]), isNull);
  });

  test(
    'details rejects a legacy coupon with more results on another page',
    () async {
      expect(await lookup(legacy, [sale], totalRecords: 101), isNull);
    },
  );
  for (final request in [query, legacy]) {
    test(
      'updateSale checks cached identity for movement ${request.movementId}',
      () async {
        await lookup(request, [sale]);
        final provider = saleMovementDetailsProvider(request);
        final controller = container.read(provider.notifier);
        controller.updateSale(other);
        controller.updateSale(
          SaleMovementTestFactory.makeDetailsItem(enterpriseId: 4),
        );
        expect(container.read(provider).value, same(sale));
        final changed = SaleMovementTestFactory.makeDetailsItem(
          totalLiquid: 55,
        );
        controller.updateSale(changed);
        expect(await container.read(provider.future), same(changed));
        verify(() => repository.search(params, request)).called(1);
      },
    );
  }
}
