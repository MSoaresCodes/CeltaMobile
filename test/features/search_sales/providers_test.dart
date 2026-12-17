import 'dart:convert';

import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/providers/http/http.dart';
import 'package:celta_inventario/features/sale_request/providers.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'data/models/payment_change/context_json_fixtures.dart';
import 'data/sale_movement_test_factory.dart';
import 'domain/entities/payment_change/payment_change_context_factory.dart';
import 'domain/entities/payment_change/payment_change_operation_factory.dart';

class _HttpClientMock extends Mock implements HttpClient {}

class _PaymentChangeDatasourceMock extends Mock
    implements IEcPaymentChangeDatasource {}

void main() {
  final params = SaleMovementTestFactory.makeRequestParams(
    crossIdentity: 'test-cross',
  );

  test(
    'ecPaymentChangeDatasourceProvider uses the shared HTTP client without sale-request state',
    () async {
      final client = _HttpClientMock();
      final container = ProviderContainer.test(
        overrides: [httpClientProvider.overrideWithValue(client)],
      );
      Future<HttpStatusResponse?> request() => client.requestWithStatus(
        url: 'https://example.test/api/SaleMovements/GetPaymentChangeContext',
        method: 'post',
        headers: const {
          'user': 'test-user',
          'accessKey': 'test-key',
          'crossIdentity': 'dGVzdC1jcm9zcw==',
        },
        body: const {
          'ActualPage': 1,
          'RecordsByPage': 50,
          'enterpriseId': 3,
          'movementId': 701,
        },
      );
      when(request).thenAnswer(
        (_) async => HttpStatusResponse(
          statusCode: 200,
          body: jsonEncode(blockedContextJson),
        ),
      );

      final repository = container.read(ecPaymentChangeRepositoryProvider);
      final context = await repository.getPaymentChangeContext(
        params,
        PaymentChangeOperationFactory.makeOriginalSelection(),
      );

      expect(context, PaymentChangeContextFactory.makeBlocked());
      verify(request).called(1);
      expect(container.exists(saleRequestArgsProvider), isFalse);
      expect(container.exists(ecSaleRequestsRepositoryProvider), isFalse);
    },
  );

  test(
    'ecPaymentChangeRepositoryProvider uses the overridden data source',
    () async {
      final datasource = _PaymentChangeDatasourceMock();
      final container = ProviderContainer.test(
        overrides: [
          ecPaymentChangeDatasourceProvider.overrideWithValue(datasource),
        ],
      );
      final save = PaymentChangeOperationFactory.makeSave();
      final committed = PaymentChangeOperationFactory.makeCommitted();
      when(
        () => datasource.changePayments(params, save),
      ).thenAnswer((_) async => committed);

      final repository = container.read(ecPaymentChangeRepositoryProvider);
      expect(await repository.changePayments(params, save), committed);
      verify(() => datasource.changePayments(params, save)).called(1);
      expect(container.exists(httpClientProvider), isFalse);
    },
  );
}
