import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/data/repositories/repositories.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/domain/repositories/repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../domain/entities/payment_change/payment_change_context_factory.dart';
import '../../domain/entities/payment_change/payment_change_entity_factory.dart';
import '../../domain/entities/payment_change/payment_change_operation_factory.dart';
import '../sale_movement_test_factory.dart';

class PaymentChangeDatasourceMock extends Mock
    implements IEcPaymentChangeDatasource {}

PaymentChangeResponse<T> success<T>(T model) =>
    (statusCode: 200, model: model, code: null, reason: null);
PaymentChangeResponse<Never> failure(
  int status, [
  String? code,
  String? reason,
]) => (statusCode: status, model: null, code: code, reason: reason);

void main() {
  final params = SaleMovementTestFactory.makeRequestParams();
  final selection = PaymentChangeOperationFactory.makeOriginalSelection();
  final input = PaymentChangeOperationFactory.makeGeneration(
    representation: PaymentChangeRepresentation.nonFiscal,
  );
  late PaymentChangeDatasourceMock datasource;
  late IEcPaymentChangeRepository repository;

  setUp(() {
    datasource = PaymentChangeDatasourceMock();
    repository = EcPaymentChangeRepositoryImpl(datasource);
  });

  final invalidResponse = throwsA(PaymentChangeFailureCode.invalidResponse);

  for (final (methodId, amount) in [(0, 100), (8, -100), (8, 0)]) {
    test(
      'previewPayments rejects balanced lines with method $methodId and amount $amount',
      () async {
        final save = PaymentChangeOperationFactory.makeSave(
          fullyAllocated: true,
        );
        final row = PaymentChangeEntityFactory.makePortion(
          allocations: [
            PaymentChangeEntityFactory.makeAllocation(
              methodId: methodId,
              amountCents: amount,
            ),
            PaymentChangeEntityFactory.makeAllocation(
              id: 42,
              methodId: 9,
              amountCents: 4190 - amount,
            ),
          ],
        );
        final preview = PaymentChangeEntityFactory.makeDraft(
          groups: [
            PaymentChangeEntityFactory.makeGroup(portions: [row]),
            save.draft.groups.last,
          ],
        );
        when(() => datasource.previewPayments(params, save)).thenAnswer(
          (_) async => success(PaymentChangeDraftModel.fromEntity(preview)),
        );
        await expectLater(
          repository.previewPayments(params, save),
          invalidResponse,
        );
      },
    );
  }

  test('previewPayments checks the returned payment groups', () async {
    final save = PaymentChangeOperationFactory.makeSave(fullyAllocated: true);
    when(() => datasource.previewPayments(params, save)).thenAnswer(
      (_) async => success(PaymentChangeDraftModel.fromEntity(save.draft)),
    );
    expect(await repository.previewPayments(params, save), save.draft);
    when(() => datasource.previewPayments(params, save)).thenAnswer(
      (_) async => success(
        PaymentChangeDraftModel.fromEntity(
          PaymentChangeEntityFactory.makeDraft(groups: []),
        ),
      ),
    );
    await expectLater(
      repository.previewPayments(params, save),
      invalidResponse,
    );
  });

  group('getPaymentChangeContext', () {
    Future<PaymentChangeResponse<PaymentChangeContextModel>> request() =>
        datasource.getPaymentChangeContext(params, selection);

    for (final context in [
      PaymentChangeContextFactory.makeEligible(),
      PaymentChangeContextFactory.makeBlocked(),
    ]) {
      test(
        'maps a matching context with eligible=${context.eligible}',
        () async {
          when(request).thenAnswer(
            (_) async => success(PaymentChangeContextModel.fromEntity(context)),
          );
          expect(
            await repository.getPaymentChangeContext(params, selection),
            context,
          );
          verify(request).called(1);
        },
      );
    }

    for (final (field, context) in [
      ('enterprise', PaymentChangeContextFactory.makeBlocked(enterpriseId: 4)),
      ('movement', PaymentChangeContextFactory.makeBlocked(movementId: 702)),
    ]) {
      test('rejects a different $field even when blocked', () async {
        when(request).thenAnswer(
          (_) async => success(PaymentChangeContextModel.fromEntity(context)),
        );
        await expectLater(
          repository.getPaymentChangeContext(params, selection),
          invalidResponse,
        );
      });
    }

    for (final (status, wireCode, code) in [
      (400, 'InvalidRequest', PaymentChangeFailureCode.invalidRequest),
      (403, 'AccessDenied', PaymentChangeFailureCode.accessDenied),
      (404, null, PaymentChangeFailureCode.movementNotFound),
      (
        500,
        'PaymentContextUnavailable',
        PaymentChangeFailureCode.paymentContextUnavailable,
      ),
      (200, null, PaymentChangeFailureCode.invalidResponse),
    ]) {
      test('maps HTTP $status to $code', () async {
        when(request).thenAnswer((_) async => failure(status, wireCode));
        await expectLater(
          repository.getPaymentChangeContext(params, selection),
          throwsA(code),
        );
      });
    }

    test('preserves the Commerce block reason', () async {
      const error = PaymentChangeBlockReason.saleCancelled;
      when(request).thenAnswer(
        (_) async => failure(409, 'PaymentChangeBlocked', 'SaleCancelled'),
      );
      await expectLater(
        repository.getPaymentChangeContext(params, selection),
        throwsA(same(error)),
      );
    });
  });

  group('generatePaymentInstallments', () {
    Future<PaymentChangeResponse<PaymentChangeGroupModel>> request() =>
        datasource.generatePaymentInstallments(params, input);

    test('maps the requested non-fiscal group', () async {
      final expected = PaymentChangeEntityFactory.makeGroup(
        representation: input.representation,
      );
      when(request).thenAnswer(
        (_) async => success(PaymentChangeGroupModel.fromEntity(expected)),
      );
      expect(
        await repository.generatePaymentInstallments(params, input),
        expected,
      );
      verify(request).called(1);
    });

    test('rejects a fiscal group for a non-fiscal request', () async {
      when(request).thenAnswer(
        (_) async => success(
          PaymentChangeGroupModel.fromEntity(
            PaymentChangeEntityFactory.makeGroup(),
          ),
        ),
      );
      await expectLater(
        repository.generatePaymentInstallments(params, input),
        invalidResponse,
      );
    });

    test('preserves a stale revision failure without retrying', () async {
      const error = PaymentChangeFailureCode.staleRevision;
      when(request).thenAnswer((_) async => failure(409, 'StaleRevision'));
      await expectLater(
        repository.generatePaymentInstallments(params, input),
        throwsA(same(error)),
      );
      verify(request).called(1);
    });
  });

  group('changePayments', () {
    final save = PaymentChangeOperationFactory.makeSave();

    test(
      'forwards the password and cancellation token for a single save',
      () async {
        final token = CancelToken('payment-save');
        final sale = PaymentChangeOperationFactory.makeUpdatedSale();
        Future<PaymentChangeResponse<SaleMovementItemModel>> request() =>
            datasource.changePayments(
              params,
              save,
              customerPassword: 'test-password',
              cancelToken: token,
            );
        when(request).thenAnswer(
          (_) async => success(SaleMovementItemModel.fromEntity(sale)),
        );

        final result = await repository.changePayments(
          params,
          save,
          customerPassword: 'test-password',
          cancelToken: token,
        );

        expect(result, sale);
        verify(request).called(1);
        verifyNoMoreInteractions(datasource);
      },
    );

    test('preserves ERP payment rejection text', () async {
      const reason = 'Finalizadora inválida para a parcela 2.';
      when(
        () => datasource.changePayments(params, save),
      ).thenAnswer((_) async => failure(400, 'InvalidPayment', reason));
      await expectLater(
        repository.changePayments(params, save),
        throwsA(
          isA<PaymentValidationFailure>().having(
            (e) => e.reason,
            'reason',
            reason,
          ),
        ),
      );
    });

    test('returns null for a committed save without details', () async {
      when(() => datasource.changePayments(params, save)).thenAnswer(
        (_) async => (statusCode: 204, model: null, code: null, reason: null),
      );
      expect(await repository.changePayments(params, save), isNull);
      verify(() => datasource.changePayments(params, save)).called(1);
    });

    for (final (status, wireCode, expected) in [
      (403, 'PasswordRequired', PaymentChangeFailureCode.accessDenied),
      (404, 'InvalidRequest', PaymentChangeFailureCode.movementNotFound),
      (409, 'InvalidTotals', PaymentChangeFailureCode.staleRevision),
      (422, 'InvalidPayment', PaymentChangeFailureCode.unsupportedPrecision),
      (403, null, PaymentChangeFailureCode.accessDenied),
      (404, null, PaymentChangeFailureCode.movementNotFound),
      (409, null, PaymentChangeFailureCode.staleRevision),
      (422, null, PaymentChangeFailureCode.unsupportedPrecision),
      (400, 'InvalidTotals', PaymentChangeFailureCode.invalidTotals),
      (200, null, PaymentChangeFailureCode.deliveryUnknown),

      (
        500,
        'PaymentChangeUnavailable',
        PaymentChangeFailureCode.paymentChangeUnavailable,
      ),
      (500, 'UnknownServerError', PaymentChangeFailureCode.deliveryUnknown),
      (400, 'UnknownValidationError', PaymentChangeFailureCode.unknown),
      (409, 'StaleRevision', PaymentChangeFailureCode.staleRevision),
      (400, 'PasswordRequired', PaymentChangeFailureCode.passwordRequired),
      (
        503,
        'PasswordVerificationUnavailable',
        PaymentChangeFailureCode.passwordVerificationUnavailable,
      ),
    ]) {
      test('maps $status $wireCode without retrying', () async {
        when(
          () => datasource.changePayments(params, save),
        ).thenAnswer((_) async => failure(status, wireCode));
        await expectLater(
          repository.changePayments(params, save),
          throwsA(expected),
        );
        verify(() => datasource.changePayments(params, save)).called(1);
      });
    }

    for (final status in [409, 503]) {
      test('handles blocked sale reason with status $status', () async {
        when(() => datasource.changePayments(params, save)).thenAnswer(
          (_) async => failure(status, 'PaymentChangeBlocked', 'SaleCancelled'),
        );
        await expectLater(
          repository.changePayments(params, save),
          throwsA(
            status == 409
                ? PaymentChangeBlockReason.saleCancelled
                : PaymentChangeFailureCode.deliveryUnknown,
          ),
        );
        verify(() => datasource.changePayments(params, save)).called(1);
      });
    }
    test('rejects details for a different sale or enterprise', () async {
      for (final json in [
        {'id': 702, 'enterpriseId': 3},
        {'id': 701, 'enterpriseId': 4},
      ]) {
        when(() => datasource.changePayments(params, save)).thenAnswer(
          (_) async => success(SaleMovementItemModel.fromJson(json)),
        );
        await expectLater(
          repository.changePayments(params, save),
          throwsA(PaymentChangeFailureCode.deliveryUnknown),
        );
      }
    });

    test(
      'transport failure leaves delivery unknown without retrying',
      () async {
        when(
          () => datasource.changePayments(params, save),
        ).thenThrow(HttpError.serverError());
        await expectLater(
          repository.changePayments(params, save),
          throwsA(PaymentChangeFailureCode.deliveryUnknown),
        );
        verify(() => datasource.changePayments(params, save)).called(1);
      },
    );
  });
}
