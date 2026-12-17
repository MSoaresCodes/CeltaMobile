import 'dart:async';
import 'dart:convert';

import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/core/providers/http/http.dart';
import 'package:celta_inventario/features/sale_request/providers.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../data/sale_movement_test_factory.dart';
import '../../domain/entities/payment_change/payment_change_operation_factory.dart';

class _HttpClientMock extends Mock implements HttpClient {}

void main() {
  final params = SaleMovementTestFactory.makeRequestParams(
    crossIdentity: 'test-cross',
  );

  final selection = PaymentChangeOperationFactory.makeOriginalSelection();
  final provider = paymentChangeCustomersControllerProvider(selection);
  late ProviderContainer container;
  late _HttpClientMock client;
  late PaymentChangeCustomersController controller;

  setUp(() {
    client = _HttpClientMock();
    container = ProviderContainer.test(
      overrides: [
        httpClientProvider.overrideWithValue(client),
        ecRequestParamsProvider().overrideWith((ref) async => params),
      ],
    );
    container.listen(provider, (_, _) {});
    controller = container.read(provider.notifier);
  });

  Future<dynamic> request(
    int enterprise,
    String query, {
    bool personalized = false,
  }) => client.request(
    url: 'https://example.test/api/Customers/SearchForMobileApp',
    method: 'post',
    headers: params.toHeaders(),
    body: {
      'params': params.toMap(),
      'enterpriseCode': enterprise,
      'searchValue': query,
      'searchByPersonalizedCode': personalized,
    },
  );

  test('build starts empty without loading customers', () {
    expect(container.read(provider).requireValue, isEmpty);
    expect(container.exists(ecRequestParamsProvider()), isFalse);
    verifyZeroInteractions(client);
  });

  for (final (description, enterprise, query, personalized, wireValue) in [
    ('name', 11, 'Silva', false, 'Silva'),
    ('personalized code', 22, '0012', true, '0012'),
    ('internal customers', 33, null, false, '-1'),
  ]) {
    test(
      'loadCustomers searches by $description for the sale enterprise',
      () async {
        final sale = PaymentChangeOperationFactory.makeOriginalSelection(
          enterpriseId: enterprise,
        );
        final saleProvider = paymentChangeCustomersControllerProvider(sale);
        container.listen(saleProvider, (_, _) {});
        final customers = [
          EntityFactory.makeBSFCustomerEntity(),
          EntityFactory.makeBSFCustomerEntity(),
        ];
        Future<dynamic> search() =>
            request(enterprise, wireValue, personalized: personalized);
        when(search).thenAnswer(
          (_) async => jsonEncode([
            for (final customer in customers)
              BSFCustomerModel.fromEntity(customer).toJson(),
          ]),
        );

        final pending = container
            .read(saleProvider.notifier)
            .loadCustomers(
              searchValue: query,
              searchByPersonalizedCode: personalized,
            );
        expect(container.read(saleProvider).isLoading, isTrue);
        await pending;
        final result = container.read(saleProvider).requireValue;
        expect(container.read(provider).requireValue, isEmpty);
        expect(
          result.map((customer) => customer.code),
          customers.map((customer) => customer.code),
        );
        verify(search).called(1);
        expect(container.exists(saleRequestArgsProvider), isFalse);
      },
    );
  }

  test('loadCustomers exposes a search failure', () async {
    final error = Exception('search failed');
    when(() => request(selection.enterpriseId, 'Silva')).thenThrow(error);
    await controller.loadCustomers(searchValue: 'Silva');
    expect(container.read(provider).error, same(error));
  });

  test('loadCustomers ignores a response after disposal', () async {
    final started = Completer<void>();
    final response = Completer<String>();
    when(() => request(selection.enterpriseId, 'Silva')).thenAnswer((_) {
      started.complete();
      return response.future;
    });
    final pending = controller.loadCustomers(searchValue: 'Silva');
    await started.future;
    container.invalidate(provider);
    await container.pump();
    response.completeError(Exception('late failure'));
    await pending;
    expect(container.read(provider).requireValue, isEmpty);
  });
}
