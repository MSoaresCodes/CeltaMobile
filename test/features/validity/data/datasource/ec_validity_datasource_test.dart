import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/providers/http/http.dart';
import 'package:celta_inventario/features/validity/data/datasource/datasource.dart';
import 'package:celta_inventario/features/validity/data/models/models.dart';
import 'package:celta_inventario/features/validity/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod/riverpod.dart';

import '../../../../mocks/mocks.dart';
import '../../domain/entities/entities.dart';

void main() {
  final params = EntityFactory.makeEcRequestParams();
  final headers = {'user': params.user, 'accessKey': params.accessKey};
  final criteria = BSFValiditySearchCriteriaModel.fromEntity(
    ValidityEntityFactory.makeSearch([8, 9]),
  );
  final insertRequest = BSFValidityInsertRequestModel.fromEntity(
    ValidityEntityFactory.makeInsertRequest(),
  );
  final updateRequest = BSFValidityUpdateRequestModel.fromEntity(
    ValidityEntityFactory.makeUpdateRequest(),
  );
  final records = [8, 9]
      .map(
        (code) => BSFValidityRecordModel.fromEntity(
          ValidityEntityFactory.makeRecord(packingCode: code),
        ),
      )
      .toList();
  final deletion = ValidityEntityFactory.makeDeletion();
  final deleteUrl =
      '${params.workingUrl}/api/Validity/DeleteProduct'
      '?enterpriseCode=25&productPackingCode=8';

  late HttpClientSpy client;
  late IEcValidityDatasource datasource;

  setUp(() {
    client = HttpClientSpy();
    datasource = EcValidityDatasource(client);
  });

  test(
    'batch save posts the three operation lists and accepts HTTP 204',
    () async {
      final batch = BSFValidityBatchSaveRequestModel.fromJson({
        'enterpriseCode': 25,
        'productCode': 4,
        'productPackingCode': 8,
        'inserts': [
          BSFValidityInsertRowModel.fromEntity(
            insertRequest.rows.first,
          ).toJson(),
        ],
        'updates': [
          BSFValidityUpdateRowModel.fromEntity(
            updateRequest.rows.single,
          ).toJson(),
        ],
        'deletedCodes': const [16],
      });
      Future<dynamic> request() => client.request(
        url: '${params.workingUrl}/api/Validity/BatchSave',
        method: 'post',
        headers: headers,
        body: {
          ...params.toMap(),
          'enterpriseCode': 25,
          'productCode': 4,
          'productPackingCode': 8,
          'inserts': [
            BSFValidityInsertRowModel.fromEntity(
              insertRequest.rows.first,
            ).toJson(),
          ],
          'updates': [
            BSFValidityUpdateRowModel.fromEntity(
              updateRequest.rows.single,
            ).toJson(),
          ],
          'deletedCodes': [16],
        },
        decodeBody: false,
      );
      when(request).thenAnswer((_) async => null);

      await datasource.saveBatch(params: params, request: batch);
      verify(request).called(1);
    },
  );

  final operations = [
    (
      endpoint: 'Search',
      payload: criteria.toJson(),
      execute: () => datasource.search(params: params, criteria: criteria),
    ),
    (
      endpoint: 'InsertProduct',
      payload: insertRequest.toJson(),
      execute: () =>
          datasource.insertProduct(params: params, request: insertRequest),
    ),
    (
      endpoint: 'Update',
      payload: updateRequest.toJson(),
      execute: () => datasource.update(params: params, request: updateRequest),
    ),
  ];

  for (final operation in operations) {
    group(operation.endpoint, () {
      Future<dynamic> request() => client.request(
        url: '${params.workingUrl}/api/Validity/${operation.endpoint}',
        method: 'post',
        headers: headers,
        body: {
          'ActualPage': params.actualPage,
          'RecordsByPage': params.recordsByPage,
          ...operation.payload,
        },
      );

      test('posts the request and decodes all returned records', () async {
        when(request).thenAnswer(
          (_) async => records.map((record) => record.toJson()).toList(),
        );

        expect(await operation.execute(), records);
        verify(request).called(1);
      });

      test('propagates API errors', () async {
        final error = ApiError('Invalid validity request');
        when(request).thenAnswer((_) async => throw error);

        await expectLater(operation.execute(), throwsA(same(error)));
      });
    });
  }

  test('Search returns an empty list for an empty response array', () async {
    when(
      () => client.request(
        url: '${params.workingUrl}/api/Validity/Search',
        method: 'post',
        headers: headers,
        body: {...params.toMap(), ...criteria.toJson()},
      ),
    ).thenAnswer((_) async => []);

    expect(
      await datasource.search(params: params, criteria: criteria),
      isEmpty,
    );
  });

  test('DeleteRecords posts the enterprise and validity codes', () async {
    const codes = [15, 16];
    Future<dynamic> request() => client.request(
      url: '${params.workingUrl}/api/Validity/DeleteRecords',
      method: 'post',
      headers: headers,
      body: {
        ...params.toMap(),
        'enterpriseCode': deletion.enterpriseCode,
        'codes': codes,
      },
      decodeBody: false,
    );
    when(request).thenAnswer((_) async => null);

    await datasource.deleteRecords(
      params: params,
      enterpriseCode: deletion.enterpriseCode,
      codes: codes,
    );
    verify(request).called(1);
  });

  group('DeleteProduct', () {
    Future<dynamic> request() => client.request(
      url: deleteUrl,
      method: 'post',
      headers: headers,
      decodeBody: false,
    );

    test(
      'posts query parameters and completes with an empty response',
      () async {
        when(request).thenAnswer((_) async => null);

        await datasource.deleteProduct(params: params, group: deletion);
        verify(request).called(1);
      },
    );

    test('propagates authorization errors', () async {
      when(request).thenAnswer((_) async => throw HttpError.unauthorized);

      await expectLater(
        datasource.deleteProduct(params: params, group: deletion),
        throwsA(HttpError.unauthorized),
      );
    });
  });

  test('Riverpod injects the shared HTTP client into the datasource', () async {
    final container = ProviderContainer.test(
      overrides: [httpClientProvider.overrideWithValue(client)],
    );
    when(
      () => client.request(
        url: deleteUrl,
        method: 'post',
        headers: headers,
        decodeBody: false,
      ),
    ).thenAnswer((_) async => null);

    await container
        .read(ecValidityDatasourceProvider)
        .deleteProduct(params: params, group: deletion);
    verify(
      () => client.request(
        url: deleteUrl,
        method: 'post',
        headers: headers,
        decodeBody: false,
      ),
    ).called(1);
  });
}
