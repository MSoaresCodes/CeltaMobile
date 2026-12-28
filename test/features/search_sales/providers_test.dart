import 'dart:convert';

import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/core/providers/http/http.dart';
import 'package:celta_inventario/features/sale_request/providers.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'data/models/payment_change/context_json_fixtures.dart';
import 'data/sale_movement_test_factory.dart';
import 'domain/entities/payment_change/payment_change_context_factory.dart';
import 'domain/entities/payment_change/payment_change_operation_factory.dart';

class _ReceiptOcrMock extends Mock implements IReceiptOcrDatasource {}

class _HttpClientMock extends Mock implements HttpClient {}

class _PaymentChangeDatasourceMock extends Mock
    implements IEcPaymentChangeDatasource {}

void main() {
  test('receipt repository uses the provided OCR datasource', () async {
    final source = _ReceiptOcrMock();
    final container = ProviderContainer.test(
      overrides: [receiptOcrDatasourceProvider.overrideWithValue(source)],
    );
    when(() => source.release('temp.jpg')).thenAnswer((_) async {});
    await container.read(receiptRepositoryProvider).release('temp.jpg');
    verify(() => source.release('temp.jpg')).called(1);
  });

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
      when(() => datasource.changePayments(params, save)).thenAnswer(
        (_) async => (statusCode: 204, model: null, code: null, reason: null),
      );

      final repository = container.read(ecPaymentChangeRepositoryProvider);
      expect(await repository.changePayments(params, save), isNull);
      verify(() => datasource.changePayments(params, save)).called(1);
      expect(container.exists(httpClientProvider), isFalse);
    },
  );

  test(
    'paymentChangeArgsProvider isolates controllers in sibling sale scopes',
    () async {
      final datasource = _PaymentChangeDatasourceMock();
      final root = ProviderContainer.test(
        overrides: [
          ecPaymentChangeDatasourceProvider.overrideWithValue(datasource),
          ecRequestParamsProvider().overrideWith((ref) async => params),
        ],
      );

      Future<ProviderContainer> open(PaymentChangeArgs args) async {
        final selection = PaymentChangeOperationFactory.makeOriginalSelection(
          enterpriseId: args.enterpriseId,
          movementId: args.movementId,
        );
        final context = PaymentChangeContextFactory.makeEligible(
          enterpriseId: args.enterpriseId,
          movementId: args.movementId,
        );
        when(
          () => datasource.getPaymentChangeContext(params, selection),
        ).thenAnswer(
          (_) async => (
            statusCode: 200,
            model: PaymentChangeContextModel.fromEntity(context),
            code: null,
            reason: null,
          ),
        );
        final scope = ProviderContainer.test(
          parent: root,
          overrides: [paymentChangeArgsProvider.overrideWithValue(args)],
        );
        scope.listen(paymentChangeEditorControllerProvider, (_, _) {});
        scope.listen(paymentChangeCustomersControllerProvider, (_, _) {});
        final session = await scope.read(
          paymentChangeContextControllerProvider.future,
        );
        expect(session.original, context);
        verify(
          () => datasource.getPaymentChangeContext(params, selection),
        ).called(1);
        return scope;
      }

      final first = await open((enterpriseId: 3, movementId: 701));
      final second = await open((enterpriseId: 4, movementId: 702));
      final draft = paymentChangeDraftControllerProvider;
      first.read(draft.notifier).openGroup(.first);
      first
          .read(draft.notifier)
          .applyGeneratedSchedule(first.read(draft)!.activeGroup!);
      first.read(draft.notifier).editSchedule(defaultMethodId: 8);
      expect(first.read(draft)!.activeGroup!.defaultMethodId, 8);
      expect(second.read(draft)!.activeGroup, isNull);
      expect(
        first.read(paymentChangeCustomersControllerProvider.notifier),
        isNot(
          same(second.read(paymentChangeCustomersControllerProvider.notifier)),
        ),
      );
      expect(
        first.read(paymentChangeEditorControllerProvider.notifier),
        isNot(
          same(second.read(paymentChangeEditorControllerProvider.notifier)),
        ),
      );
      expect(root.exists(paymentChangeContextControllerProvider), isFalse);
    },
  );
}
