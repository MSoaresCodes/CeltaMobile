import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/features/validity/data/datasource/datasource.dart';
import 'package:celta_inventario/features/validity/data/models/models.dart';
import 'package:celta_inventario/features/validity/data/repository/repository.dart';
import 'package:celta_inventario/features/validity/domain/repository/repository.dart';
import 'package:celta_inventario/features/validity/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod/riverpod.dart';

import '../../../../mocks/mocks.dart';
import '../../domain/entities/entities.dart';

class _ValidityDatasourceMock extends Mock implements IEcValidityDatasource {}

void main() {
  final params = EntityFactory.makeEcRequestParams();
  final criteria = ValidityEntityFactory.makeSearch([8, 9]);
  final insert = ValidityEntityFactory.makeInsertRequest();
  final update = ValidityEntityFactory.makeUpdateRequest();
  final deletion = ValidityEntityFactory.makeDeletion(enterpriseCode: 91);
  final records = [
    ValidityEntityFactory.makeRecord(),
    ValidityEntityFactory.makeRecord(packingCode: 9),
  ];
  final models = records.map(BSFValidityRecordModel.fromEntity).toList();

  late _ValidityDatasourceMock datasource;
  late IEcValidityRepository repository;

  setUp(() {
    datasource = _ValidityDatasourceMock();
    repository = EcValidityRepositoryImpl(datasource);
  });

  final operations = [
    (
      name: 'search',
      callDatasource: () => datasource.search(
        params: params,
        criteria: BSFValiditySearchCriteriaModel.fromEntity(criteria),
      ),
      callRepository: () =>
          repository.search(params: params, criteria: criteria),
    ),
    (
      name: 'insertProduct',
      callDatasource: () => datasource.insertProduct(
        params: params,
        request: BSFValidityInsertRequestModel.fromEntity(insert),
      ),
      callRepository: () =>
          repository.insertProduct(params: params, request: insert),
    ),
    (
      name: 'update',
      callDatasource: () => datasource.update(
        params: params,
        request: BSFValidityUpdateRequestModel.fromEntity(update),
      ),
      callRepository: () => repository.update(params: params, request: update),
    ),
  ];

  for (final operation in operations) {
    group(operation.name, () {
      test(
        'forwards session parameters and enterprise and returns domain entities',
        () async {
          when(operation.callDatasource).thenAnswer((_) async => models);

          final result = await operation.callRepository();

          expect(result, records);
          for (final record in result) {
            expect(record, isNot(isA<BSFValidityRecordModel>()));
            expect(record.product, isNot(isA<BSFValidityProductModel>()));
          }
          verify(operation.callDatasource).called(1);
        },
      );

      test('propagates datasource errors', () async {
        final error = ApiError('Invalid validity request');
        when(operation.callDatasource).thenAnswer((_) async => throw error);

        await expectLater(operation.callRepository(), throwsA(same(error)));
      });
    });
  }

  test('deleteRecords forwards the exact validity codes and errors', () async {
    const codes = [15, 16];
    Future<void> delete() => datasource.deleteRecords(
      params: params,
      enterpriseCode: deletion.enterpriseCode,
      codes: codes,
    );
    when(delete).thenAnswer((_) async => throw HttpError.unauthorized);

    await expectLater(
      repository.deleteRecords(
        params: params,
        enterpriseCode: deletion.enterpriseCode,
        codes: codes,
      ),
      throwsA(HttpError.unauthorized),
    );
    verify(delete).called(1);
  });

  group('deleteProduct', () {
    Future<void> delete() =>
        datasource.deleteProduct(params: params, group: deletion);

    test(
      'forwards session parameters and the requested enterprise and packing',
      () async {
        when(delete).thenAnswer((_) async {});

        await repository.deleteProduct(params: params, group: deletion);

        verify(delete).called(1);
      },
    );

    test('propagates datasource errors', () async {
      when(delete).thenAnswer((_) async => throw HttpError.unauthorized);

      await expectLater(
        repository.deleteProduct(params: params, group: deletion),
        throwsA(HttpError.unauthorized),
      );
    });

    test('Riverpod injects the Validity datasource', () async {
      final container = ProviderContainer.test(
        overrides: [ecValidityDatasourceProvider.overrideWithValue(datasource)],
      );
      when(delete).thenAnswer((_) async {});

      await container
          .read(ecValidityRepositoryProvider)
          .deleteProduct(params: params, group: deletion);

      verify(delete).called(1);
    });
  });
}
