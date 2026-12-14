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

class SaleDetailsRepositoryMock extends Mock
    implements IEcSaleMovementRepository {}

void main() {
  final params = SaleMovementTestFactory.makeRequestParams();
  final query = SaleMovementQuery.details(
    enterpriseId: 42,
    billingDay: DateTime(2026, 12, 14),
    documentNumber: '00123',
  );
  late SaleDetailsRepositoryMock repository;
  late ProviderContainer container;

  setUp(() {
    repository = SaleDetailsRepositoryMock();
    container = ProviderContainer(
      overrides: [
        ecRequestParamsProvider().overrideWith((ref) => params),
        ecSaleMovementRepositoryProvider.overrideWith((ref) => repository),
      ],
    );
    addTearDown(container.dispose);
    final page = SaleMovementModel.fromJson(const {
      'totalRecords': 2,
      'recordsByPage': 100,
      'recordsOnThisPage': 2,
      'totalPages': 1,
      'actualPage': 1,
      'collection': [
        {'id': 17, 'enterpriseId': 42, 'documentNumber': '00123'},
        {'id': 18, 'enterpriseId': 42, 'documentNumber': '00123'},
      ],
    }).toEntity();
    when(() => repository.search(params, query)).thenAnswer((_) async => page);
  });

  test(
    'details sends the lookup parameters and returns the first result',
    () async {
      final details = await container.read(
        saleMovementDetailsProvider(query).future,
      );
      expect(details?.id, 17);
      verify(() => repository.search(params, query)).called(1);
    },
  );

  test('details returns null for an empty API result', () async {
    final emptyPage = SaleMovementModel.fromJson(const {
      'totalRecords': 0,
      'recordsByPage': 100,
      'recordsOnThisPage': 0,
      'totalPages': 0,
      'actualPage': 1,
      'collection': [],
    }).toEntity();
    when(
      () => repository.search(params, query),
    ).thenAnswer((_) async => emptyPage);
    expect(
      await container.read(saleMovementDetailsProvider(query).future),
      isNull,
    );
  });
}
