import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/data/repositories/repositories.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../sale_movement_test_factory.dart';

class SaleMovementDatasourceMock extends Mock
    implements IEcSaleMovementDatasource {}

void main() {
  final params = SaleMovementTestFactory.makeRequestParams();
  final query = SaleMovementQuery.daily(
    enterpriseId: 42,
    billingDay: DateTime(2026, 12, 31),
  );

  test('search maps an empty page to a domain entity', () async {
    final datasource = SaleMovementDatasourceMock();
    final model = SaleMovementModel.fromJson(const {
      'totalRecords': 0,
      'recordsByPage': 100,
      'recordsOnThisPage': 0,
      'totalPages': 0,
      'actualPage': 1,
      'collection': [],
    });
    when(() => datasource.search(params, query)).thenAnswer((_) async => model);

    final page = await EcSaleMovementRepositoryImpl(
      datasource,
    ).search(params, query);

    expect(page.runtimeType, SaleMovementEntity);
    expect(page.collection, isEmpty);
    verify(() => datasource.search(params, query)).called(1);
  });

  test('search propagates a datasource failure', () async {
    final datasource = SaleMovementDatasourceMock();
    final error = StateError('Connection failed');
    when(() => datasource.search(params, query)).thenThrow(error);

    await expectLater(
      EcSaleMovementRepositoryImpl(datasource).search(params, query),
      throwsA(same(error)),
    );
  });
}
