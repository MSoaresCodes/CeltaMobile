import 'dart:async';
import 'dart:convert';

import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/core/providers/http/http.dart';
import 'package:celta_inventario/features/sale_request/providers.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../data/sale_movement_test_factory.dart';
import '../../domain/entities/payment_change/payment_change_context_factory.dart';
import '../../domain/entities/payment_change/payment_change_operation_factory.dart';

class _HttpClientMock extends Mock implements HttpClient {}

void main() {
  final params = SaleMovementTestFactory.makeRequestParams(
    crossIdentity: 'test-cross',
  );

  final selection = PaymentChangeOperationFactory.makeOriginalSelection();
  final provider = paymentChangeCustomersControllerProvider;
  late ProviderContainer container;
  late _HttpClientMock client;
  late PaymentChangeCustomersController controller;

  final session = paymentChangeContextControllerProvider;

  ProviderContainer scope(int enterprise, {bool canChangeCustomer = true}) {
    final scoped = ProviderContainer.test(
      overrides: [
        session.overrideWithBuild(
          (_, _) async => PaymentChangeContextState.initial(
            PaymentChangeContextFactory.makeEligible(
              enterpriseId: enterprise,
              canChangeCustomer: canChangeCustomer,
            ),
          ),
        ),
        httpClientProvider.overrideWithValue(client),
        ecRequestParamsProvider().overrideWith((ref) async => params),
      ],
    );
    scoped.listen(session, (_, _) {});
    scoped.listen(provider, (_, _) {});
    return scoped;
  }

  setUp(() {
    client = _HttpClientMock();
    container = scope(selection.enterpriseId);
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

  test('loadCustomers skips a stopped editing session', () async {
    await container.read(session.future);
    container
        .read(session.notifier)
        .stopEditing(PaymentChangeFailureCode.accessDenied);
    await controller.loadCustomers();
    verifyZeroInteractions(client);
  });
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
        final scoped = scope(enterprise);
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

        await scoped.read(session.future);
        final pending = scoped
            .read(provider.notifier)
            .loadCustomers(
              searchValue: query,
              searchByPersonalizedCode: personalized,
            );
        expect(scoped.read(provider).isLoading, isTrue);
        await pending;
        final result = scoped.read(provider).requireValue;
        expect(container.read(provider).requireValue, isEmpty);
        expect(
          result.map((customer) => customer.code),
          customers.map((customer) => customer.code),
        );
        verify(search).called(1);
        expect(scoped.exists(saleRequestArgsProvider), isFalse);
      },
    );
  }

  test('loadCustomers exposes a search failure', () async {
    await container.read(session.future);
    final error = Exception('search failed');
    when(() => request(selection.enterpriseId, 'Silva')).thenThrow(error);
    await controller.loadCustomers(searchValue: 'Silva');
    expect(container.read(provider).error, same(error));
  });

  test('loadCustomers ignores a response after disposal', () async {
    await container.read(session.future);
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

  test(
    'loadCustomers skips search when the session restricts changes',
    () async {
      final restricted = scope(
        selection.enterpriseId,
        canChangeCustomer: false,
      );
      await restricted.read(session.future);
      await restricted
          .read(provider.notifier)
          .loadCustomers(searchValue: 'Silva');
      expect(restricted.exists(ecRequestParamsProvider()), isFalse);
      verifyZeroInteractions(client);
    },
  );
}
