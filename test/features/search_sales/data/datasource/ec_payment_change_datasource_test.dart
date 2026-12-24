import 'dart:convert';

import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/data/repositories/repositories.dart';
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

      final response = await datasource.getPaymentChangeContext(
        params,
        selection,
      );

      expect(
        response.model!.toEntity(),
        PaymentChangeContextFactory.makeEligible(),
      );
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

      final response = await datasource.getPaymentChangeContext(
        params,
        originalSelection,
      );

      expect(
        response.model!.toEntity(),
        PaymentChangeContextFactory.makeBlocked(),
      );
    },
  );

  test('getPaymentChangeContext preserves the raw failure code', () async {
    respond(403, '{"code":"AccessDenied"}');
    final response = await datasource.getPaymentChangeContext(
      params,
      originalSelection,
    );
    expect(response.statusCode, 403);
    expect(response.code, 'AccessDenied');
    expect(response.model, isNull);
  });

  test('getPaymentChangeContext returns no model for malformed data', () async {
    for (final body in [
      '{',
      '[]',
      '{"eligible":true}',
      jsonEncode(Map.of(eligibleContextJson)..remove('replacementOptions')),
    ]) {
      respond(200, body);
      final response = await datasource.getPaymentChangeContext(
        params,
        originalSelection,
      );
      expect(response.statusCode, 200);
      expect(response.model, isNull);
    }
  });

  test(
    'missing replacement options surface as a typed contract failure',
    () async {
      respond(
        200,
        jsonEncode(Map.of(eligibleContextJson)..remove('replacementOptions')),
      );
      final repository = EcPaymentChangeRepositoryImpl(datasource);

      await expectLater(
        repository.getPaymentChangeContext(params, originalSelection),
        throwsA(PaymentChangeFailureCode.invalidResponse),
      );
      verify(
        () => client.requestWithStatus(
          url: url,
          method: 'post',
          headers: headers,
          body: originalBody,
        ),
      ).called(1);
      verifyNoMoreInteractions(client);
    },
  );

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
      final response = await datasource.generatePaymentInstallments(
        params,
        generation,
      );
      expect(
        response.model!.toEntity(),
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

  test('generatePaymentInstallments preserves the block reason', () async {
    respond(
      409,
      '{"code":"PaymentChangeBlocked","reason":"SaleCancelled"}',
      endpoint: generateUrl,
      request: generationBody,
    );
    final response = await datasource.generatePaymentInstallments(
      params,
      generation,
    );
    expect(response.statusCode, 409);
    expect(response.code, 'PaymentChangeBlocked');
    expect(response.reason, 'SaleCancelled');
  });

  for (final (count, intervalDays) in [(1, null), (3, 30)]) {
    test(
      'replacement generation sends the exact schedule for $count rows',
      () async {
        final input = PaymentChangeOperationFactory.makeGeneration(
          representation: PaymentChangeRepresentation.nonFiscal,
          discount: PaymentChangeEntityFactory.makeAdjustment(
            type: PaymentChangeAdjustmentType.percentage,
          ),
          replacementSchedule:
              PaymentChangeOperationFactory.makeReplacementSchedule(
                count: count,
                intervalDays: intervalDays,
              ),
        );
        final request = {
          ...generationBody,
          'replacementSchedule': {
            'count': count,
            'firstDueDate': '2026-12-16',
            'intervalDays': ?intervalDays,
          },
        };
        final expected = {
          ...groupJson,
          'portions': [
            for (var i = 0; i < count; i++)
              {
                ...portionJson,
                'id': 0,
                'dueDate': ['2026-12-16', '2027-01-15', '2027-02-14'][i],
                'amountCents': count == 1 ? 4190 : (i == 2 ? 1396 : 1397),
                'allocations': [],
              },
          ],
        };
        respond(
          200,
          jsonEncode(expected),
          endpoint: generateUrl,
          request: request,
        );
        final repository = EcPaymentChangeRepositoryImpl(datasource);

        expect(
          await repository.generatePaymentInstallments(params, input),
          PaymentChangeGroupModel.fromJson(expected).toEntity(),
        );
        verify(
          () => client.requestWithStatus(
            url: generateUrl,
            method: 'post',
            headers: headers,
            body: request,
          ),
        ).called(1);
        verifyNoMoreInteractions(client);
      },
    );
  }

  test(
    'repository rejects a mismatched representation returned by Commerce',
    () async {
      respond(
        200,
        jsonEncode({...groupJson, 'representation': 'fiscal'}),
        endpoint: generateUrl,
        request: generationBody,
      );
      final repository = EcPaymentChangeRepositoryImpl(datasource);

      await expectLater(
        repository.generatePaymentInstallments(params, generation),
        throwsA(PaymentChangeFailureCode.invalidResponse),
      );
    },
  );

  const saveUrl = 'https://example.test/api/SaleMovements/ChangePayments';
  final save = PaymentChangeOperationFactory.makeSave(
    draft: PaymentChangeEntityFactory.makeDraft(
      groups: [
        for (final representation in PaymentChangeRepresentation.values)
          PaymentChangeEntityFactory.makeGroup(
            representation: representation,
            portions: [PaymentChangeEntityFactory.makeNewPortion()],
          ),
      ],
    ),
  );
  const replacementGroup = {
    'baseDate': '2026-11-18',
    'dueCents': 4190,
    'conditionId': 5,
    'composition': '30',
    'portions': [
      {
        'id': 0,
        'dueDate': '2026-11-18',
        'amountCents': 4190,
        'changeCents': 0,
        'financialCreditCents': 0,
        'allocations': [
          {'id': 0, 'methodId': 8, 'amountCents': 4190},
        ],
      },
    ],
  };
  final saveBody = {
    ...originalBody,
    'customerId': 10,
    'covenantId': 9,
    'revision': 'r7',
    'draft': {
      'discount': const {'type': 'cents', 'value': 250},
      'groups': [
        {...replacementGroup, 'representation': 'fiscal'},
        {...replacementGroup, 'representation': 'nonFiscal'},
      ],
    },
  };

  test(
    'previewPayments posts the draft without credentials in the body',
    () async {
      respond(
        200,
        jsonEncode(saveBody['draft']),
        endpoint: 'https://example.test/api/SaleMovements/PreviewPayments',
        request: saveBody,
      );
      final result = await datasource.previewPayments(params, save);
      expect(result.model!.groups.length, 2);
    },
  );

  test(
    'replacement save propagates the Commerce method rejection without retry',
    () async {
      respond(
        400,
        '{"code":"InvalidMethod"}',
        endpoint: saveUrl,
        request: saveBody,
      );
      final repository = EcPaymentChangeRepositoryImpl(datasource);

      await expectLater(
        repository.changePayments(params, save),
        throwsA(PaymentChangeFailureCode.invalidMethod),
      );
      verify(
        () => client.requestWithStatus(
          url: saveUrl,
          method: 'post',
          headers: headers,
          body: saveBody,
        ),
      ).called(1);
      verifyNoMoreInteractions(client);
    },
  );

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
        outcome.model,
        isA<SaleMovementItemModel>()
            .having((value) => value.id, 'sale ID', 701)
            .having((value) => value.enterpriseId, 'enterprise ID', 3),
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
      expect((await datasource.changePayments(params, save)).statusCode, 204);
    },
  );

  test(
    'changePayments preserves unreadable responses without guessing a failure',
    () async {
      for (final status in [200, 403, 404, 409, 422, 500]) {
        respond(status, 'Not JSON', endpoint: saveUrl, request: saveBody);
        final response = await datasource.changePayments(params, save);
        expect(response.statusCode, status);
        expect(response.model, isNull);
        expect(response.code, isNull);
      }
    },
  );

  test('changePayments reports cancellation as a transport error', () async {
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
    await expectLater(
      datasource.changePayments(params, save, cancelToken: token),
      throwsA(isA<HttpError>()),
    );
  });

  test('changePayments propagates a transport error without retry', () async {
    when(
      () => client.requestWithStatus(
        url: saveUrl,
        method: 'post',
        headers: headers,
        body: saveBody,
      ),
    ).thenThrow(HttpError.serverError);
    await expectLater(
      datasource.changePayments(params, save),
      throwsA(HttpError.serverError),
    );
    verify(
      () => client.requestWithStatus(
        url: saveUrl,
        method: 'post',
        headers: headers,
        body: saveBody,
      ),
    ).called(1);
  });
}
