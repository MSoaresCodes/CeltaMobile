import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/repositories/repositories.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../data/sale_movement_test_factory.dart';

class DailySalesRepositoryMock extends Mock
    implements IEcSaleMovementRepository {}

void main() {
  final params = SaleMovementTestFactory.makeRequestParams();
  final query = SaleMovementQuery.daily(
    enterpriseId: 42,
    billingDay: DateTime(2026, 12, 14),
    page: 2,
    cancelled: true,
  );
  late DailySalesRepositoryMock repository;
  late ProviderContainer container;

  setUp(() {
    repository = DailySalesRepositoryMock();
    container = ProviderContainer(
      overrides: [
        ecRequestParamsProvider().overrideWith((ref) => params),
        ecSaleMovementRepositoryProvider.overrideWith((ref) => repository),
      ],
    );
    addTearDown(container.dispose);
  });

  test(
    'dailySales loads the requested enterprise, day, status and page',
    () async {
      final page = SaleMovementModel.fromJson(const {
        'totalRecords': 101,
        'recordsByPage': 100,
        'recordsOnThisPage': 1,
        'totalPages': 2,
        'actualPage': 2,
        'collection': [
          {'id': 17, 'documentNumber': '00123'},
        ],
      }).toEntity();
      when(
        () => repository.search(params, query),
      ).thenAnswer((_) async => page);

      expect(await container.read(dailySalesProvider(query).future), page);
      verify(() => repository.search(params, query)).called(1);
    },
  );

  test('dailySales exposes a request failure for retry', () async {
    final error = StateError('Connection failed');
    when(() => repository.search(params, query)).thenThrow(error);

    await expectLater(
      container.read(dailySalesProvider(query).future),
      throwsA(same(error)),
    );
  });

  test(
    'dailySales stops before calling the repository if credentials fail',
    () async {
      final error = StateError('Credentials unavailable');
      final withoutCredentials = ProviderContainer(
        overrides: [
          ecRequestParamsProvider().overrideWith((ref) => throw error),
          ecSaleMovementRepositoryProvider.overrideWith((ref) => repository),
        ],
      );
      addTearDown(withoutCredentials.dispose);

      await expectLater(
        withoutCredentials.read(dailySalesProvider(query).future),
        throwsA(same(error)),
      );
      verifyZeroInteractions(repository);
    },
  );
}
