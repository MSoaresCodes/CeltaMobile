import 'dart:convert';

import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../domain/entities/payment_change/payment_change_context_factory.dart';
import '../../domain/entities/payment_change/payment_change_entity_factory.dart';
import '../../domain/entities/payment_change/payment_change_operation_factory.dart';
import '../models/payment_change/context_json_fixtures.dart';
import '../models/payment_change/schedule/schedule_json_fixtures.dart';
import '../sale_movement_test_factory.dart';

class PaymentChangeHttpClientMock extends Mock implements HttpClient {}

void main() {
  final params = SaleMovementTestFactory.makeRequestParams(
    crossIdentity: 'test-cross',
  );
  const url = 'https://example.test/api/SaleMovements/GetPaymentChangeContext';
  const headers = {
    'user': 'test-user',
    'accessKey': 'test-key',
    'crossIdentity': 'dGVzdC1jcm9zcw==',
  };
  const originalBody = {
    'ActualPage': 1,
    'RecordsByPage': 50,
    'enterpriseId': 3,
    'movementId': 701,
  };
  final originalSelection =
      PaymentChangeOperationFactory.makeOriginalSelection();
  late PaymentChangeHttpClientMock client;
  late IEcPaymentChangeDatasource datasource;

  setUp(() {
    client = PaymentChangeHttpClientMock();
    datasource = EcPaymentChangeDatasource(client);
  });

  void respond(
    int status,
    String body, {
    Map request = originalBody,
    String endpoint = url,
  }) {
    when(
      () => client.requestWithStatus(
        url: endpoint,
        method: 'post',
        headers: headers,
        body: request,
      ),
    ).thenAnswer(
      (_) async => HttpStatusResponse(statusCode: status, body: body),
    );
  }

  final selections = [
    ('initial lookup omits selection IDs', originalSelection, originalBody),
    (
      'customer-only refresh clears the covenant',
      PaymentChangeOperationFactory.makeCustomerSelection(),
      const {...originalBody, 'customerId': 10},
    ),
    (
      'refresh sends the selected customer and covenant',
      PaymentChangeOperationFactory.makeCustomerSelection(covenantId: 9),
      const {...originalBody, 'customerId': 10, 'covenantId': 9},
    ),
  ];

  for (final (description, selection, body) in selections) {
    test('getPaymentChangeContext $description', () async {
      respond(200, jsonEncode(eligibleContextJson), request: body);

      final model = await datasource.getPaymentChangeContext(params, selection);

      expect(model.toEntity(), PaymentChangeContextFactory.makeEligible());
      verify(
        () => client.requestWithStatus(
          url: url,
          method: 'post',
          headers: headers,
          body: body,
        ),
      ).called(1);
    });
  }

  test(
    'getPaymentChangeContext returns an ineligible context from HTTP 200',
    () async {
      respond(200, jsonEncode(blockedContextJson));

      final model = await datasource.getPaymentChangeContext(
        params,
        originalSelection,
      );

      expect(model.toEntity(), PaymentChangeContextFactory.makeBlocked());
    },
  );

  final lookupErrors = [
    (400, 'InvalidRequest', PaymentChangeFailureCode.invalidRequest),
    (403, 'AccessDenied', PaymentChangeFailureCode.accessDenied),
    (404, 'MovementNotFound', PaymentChangeFailureCode.movementNotFound),
    (
      500,
      'PaymentContextUnavailable',
      PaymentChangeFailureCode.paymentContextUnavailable,
    ),
  ];
  for (final (status, wireCode, code) in lookupErrors) {
    test(
      'getPaymentChangeContext retains HTTP $status and its typed code',
      () async {
        respond(status, jsonEncode({'code': wireCode}));

        await expectLater(
          datasource.getPaymentChangeContext(params, originalSelection),
          throwsA(
            isA<PaymentChangeResponseException>()
                .having((error) => error.statusCode, 'status', status)
                .having((error) => error.failure.code, 'failure code', code),
          ),
        );
      },
    );
  }

  test(
    'getPaymentChangeContext preserves HTTP status for an unreadable error',
    () async {
      respond(404, 'Not Found');

      await expectLater(
        datasource.getPaymentChangeContext(params, originalSelection),
        throwsA(
          isA<PaymentChangeResponseException>()
              .having((error) => error.statusCode, 'status', 404)
              .having(
                (error) => error.failure.code,
                'failure code',
                PaymentChangeFailureCode.unknown,
              ),
        ),
      );
    },
  );

  test('getPaymentChangeContext rejects malformed success responses', () async {
    for (final body in ['{', '[]', '{"eligible":true}']) {
      respond(200, body);
      await expectLater(
        datasource.getPaymentChangeContext(params, originalSelection),
        throwsA(
          isA<PaymentChangeResponseException>().having(
            (error) => error.failure.code,
            'failure code',
            PaymentChangeFailureCode.invalidResponse,
          ),
        ),
      );
    }
  });

  test('getPaymentChangeContext propagates transport failures', () async {
    when(
      () => client.requestWithStatus(
        url: url,
        method: 'post',
        headers: headers,
        body: originalBody,
      ),
    ).thenThrow(HttpError.serverError);

    await expectLater(
      datasource.getPaymentChangeContext(params, originalSelection),
      throwsA(HttpError.serverError),
    );
  });

  const generateUrl =
      'https://example.test/api/SaleMovements/GeneratePaymentInstallments';
  final generation = PaymentChangeOperationFactory.makeGeneration(
    representation: PaymentChangeRepresentation.nonFiscal,
    discount: PaymentChangeEntityFactory.makeAdjustment(
      type: PaymentChangeAdjustmentType.percentage,
    ),
  );
  const generationBody = {
    ...originalBody,
    'customerId': 10,
    'revision': 'r7',
    'representation': 'nonFiscal',
    'baseDate': '2026-11-18',
    'conditionId': 5,
    'discount': adjustmentJson,
    'surcharge': null,
  };

  test(
    'generatePaymentInstallments posts and decodes one representation',
    () async {
      respond(
        200,
        jsonEncode(groupJson),
        endpoint: generateUrl,
        request: generationBody,
      );
      final model = await datasource.generatePaymentInstallments(
        params,
        generation,
      );
      expect(
        model.toEntity(),
        PaymentChangeEntityFactory.makeGroup(
          representation: PaymentChangeRepresentation.nonFiscal,
        ),
      );
      verify(
        () => client.requestWithStatus(
          url: generateUrl,
          method: 'post',
          headers: headers,
          body: generationBody,
        ),
      ).called(1);
    },
  );

  for (final (status, wireCode, code, reason) in [
    (409, 'StaleRevision', PaymentChangeFailureCode.staleRevision, null),
    (
      409,
      'PaymentChangeBlocked',
      PaymentChangeFailureCode.paymentChangeBlocked,
      'SaleCancelled',
    ),
    (
      422,
      'UnsupportedPrecision',
      PaymentChangeFailureCode.unsupportedPrecision,
      null,
    ),
  ]) {
    test('generatePaymentInstallments retains $wireCode', () async {
      respond(
        status,
        jsonEncode({'code': wireCode, 'reason': ?reason}),
        endpoint: generateUrl,
        request: generationBody,
      );
      await expectLater(
        datasource.generatePaymentInstallments(params, generation),
        throwsA(
          isA<PaymentChangeResponseException>()
              .having((error) => error.statusCode, 'status', status)
              .having((error) => error.failure.code, 'code', code)
              .having(
                (error) => error.failure.reason,
                'reason',
                reason == null ? null : PaymentChangeBlockReason.saleCancelled,
              ),
        ),
      );
    });
  }

  const saveUrl = 'https://example.test/api/SaleMovements/ChangePayments';
  final save = PaymentChangeOperationFactory.makeSave();
  final saveBody = {
    ...originalBody,
    'customerId': 10,
    'covenantId': 9,
    'revision': 'r7',
    'draft': {
      'discount': const {'type': 'cents', 'value': 250},
      'groups': [
        {...groupJson, 'representation': 'fiscal'},
        groupJson,
      ],
    },
  };

  test(
    'changePayments sends all groups and the supplied password in a single POST',
    () async {
      final request = {...saveBody, 'customerPassword': 'test-password'};
      respond(
        200,
        '{"id":701,"enterpriseId":3}',
        endpoint: saveUrl,
        request: request,
      );
      final outcome = await datasource.changePayments(
        params,
        save,
        customerPassword: 'test-password',
      );
      expect(
        outcome,
        isA<PaymentChangeCommittedEntity>()
            .having((value) => value.sale?.id, 'sale ID', 701)
            .having((value) => value.sale?.enterpriseId, 'enterprise ID', 3),
      );
      verify(
        () => client.requestWithStatus(
          url: saveUrl,
          method: 'post',
          headers: headers,
          body: request,
        ),
      ).called(1);
      verifyNoMoreInteractions(client);
    },
  );

  test(
    'changePayments treats HTTP 204 as committed and omits an absent password',
    () async {
      respond(204, '', endpoint: saveUrl, request: saveBody);
      expect(
        await datasource.changePayments(params, save),
        const PaymentChangeCommittedEntity(),
      );
    },
  );

  for (final (status, code) in [
    (403, PaymentChangeFailureCode.accessDenied),
    (404, PaymentChangeFailureCode.movementNotFound),
    (422, PaymentChangeFailureCode.unsupportedPrecision),
  ]) {
    test(
      'changePayments recognizes HTTP $status without a readable body',
      () async {
        respond(status, '', endpoint: saveUrl, request: saveBody);
        expect(
          await datasource.changePayments(params, save),
          PaymentChangeOperationFactory.makeRejected(code: code),
        );
      },
    );
  }
  test(
    'changePayments distinguishes conflict, rejection and uncertain server errors',
    () async {
      for (final (status, wireCode, matcher) in [
        (
          409,
          'StaleRevision',
          isA<PaymentChangeConflictEntity>().having(
            (value) => value.failure.code,
            'code',
            PaymentChangeFailureCode.staleRevision,
          ),
        ),
        (
          400,
          'PasswordRequired',
          isA<PaymentChangeRejectedEntity>().having(
            (value) => value.failure.code,
            'code',
            PaymentChangeFailureCode.passwordRequired,
          ),
        ),
        (
          503,
          'PasswordVerificationUnavailable',
          isA<PaymentChangeDeliveryUnknownEntity>().having(
            (value) => value.failure?.code,
            'code',
            PaymentChangeFailureCode.passwordVerificationUnavailable,
          ),
        ),
      ]) {
        respond(
          status,
          jsonEncode({'code': wireCode}),
          endpoint: saveUrl,
          request: saveBody,
        );
        expect(await datasource.changePayments(params, save), matcher);
      }
    },
  );

  test(
    'changePayments returns unknown delivery for empty or mismatched HTTP 200 responses',
    () async {
      for (final body in [
        '',
        '{"id":702,"enterpriseId":3}',
        '{"id":701,"enterpriseId":4}',
      ]) {
        respond(200, body, endpoint: saveUrl, request: saveBody);
        expect(
          await datasource.changePayments(params, save),
          isA<PaymentChangeDeliveryUnknownEntity>().having(
            (value) => value.failure?.code,
            'code',
            PaymentChangeFailureCode.invalidResponse,
          ),
        );
      }
    },
  );

  test('changePayments returns unknown delivery after cancellation', () async {
    final token = CancelToken('payment-save')..cancel();
    when(
      () => client.requestWithStatus(
        url: saveUrl,
        method: 'post',
        headers: headers,
        body: saveBody,
        cancelToken: token,
      ),
    ).thenAnswer((_) async => null);
    expect(
      await datasource.changePayments(params, save, cancelToken: token),
      const PaymentChangeDeliveryUnknownEntity(),
    );
  });

  test(
    'changePayments returns unknown delivery after a transport error without retry',
    () async {
      when(
        () => client.requestWithStatus(
          url: saveUrl,
          method: 'post',
          headers: headers,
          body: saveBody,
        ),
      ).thenThrow(HttpError.serverError);
      expect(
        await datasource.changePayments(params, save),
        const PaymentChangeDeliveryUnknownEntity(),
      );
      verify(
        () => client.requestWithStatus(
          url: saveUrl,
          method: 'post',
          headers: headers,
          body: saveBody,
        ),
      ).called(1);
    },
  );
}
