import 'package:celta_inventario/core/domain/contracts/contracts.dart';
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

  final invalidResponse = throwsA(
    isA<PaymentChangeResponseException>()
        .having((e) => e.statusCode, 'status', 200)
        .having(
          (e) => e.failure.code,
          'code',
          PaymentChangeFailureCode.invalidResponse,
        ),
  );

  group('getPaymentChangeContext', () {
    Future<PaymentChangeContextModel> request() =>
        datasource.getPaymentChangeContext(params, selection);

    for (final context in [
      PaymentChangeContextFactory.makeEligible(),
      PaymentChangeContextFactory.makeBlocked(),
    ]) {
      test(
        'maps a matching context with eligible=${context.eligible}',
        () async {
          when(request).thenAnswer(
            (_) async => PaymentChangeContextModel.fromEntity(context),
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
          (_) async => PaymentChangeContextModel.fromEntity(context),
        );
        await expectLater(
          repository.getPaymentChangeContext(params, selection),
          invalidResponse,
        );
      });
    }

    test('preserves the Commerce block reason and status', () async {
      final error = PaymentChangeResponseException(
        statusCode: 422,
        failure: PaymentChangeOperationFactory.makeFailure(
          code: PaymentChangeFailureCode.paymentChangeBlocked,
          reason: PaymentChangeBlockReason.saleCancelled,
        ),
      );
      when(request).thenThrow(error);
      await expectLater(
        repository.getPaymentChangeContext(params, selection),
        throwsA(same(error)),
      );
    });
  });

  group('generatePaymentInstallments', () {
    Future<PaymentChangeGroupModel> request() =>
        datasource.generatePaymentInstallments(params, input);

    test('maps the requested non-fiscal group', () async {
      final expected = PaymentChangeEntityFactory.makeGroup(
        representation: input.representation,
      );
      when(
        request,
      ).thenAnswer((_) async => PaymentChangeGroupModel.fromEntity(expected));
      expect(
        await repository.generatePaymentInstallments(params, input),
        expected,
      );
      verify(request).called(1);
    });

    test('rejects a fiscal group for a non-fiscal request', () async {
      when(request).thenAnswer(
        (_) async => PaymentChangeGroupModel.fromEntity(
          PaymentChangeEntityFactory.makeGroup(),
        ),
      );
      await expectLater(
        repository.generatePaymentInstallments(params, input),
        invalidResponse,
      );
    });

    test('preserves a stale revision failure without retrying', () async {
      final error = PaymentChangeResponseException(
        statusCode: 409,
        failure: PaymentChangeOperationFactory.makeFailure(
          code: PaymentChangeFailureCode.staleRevision,
        ),
      );
      when(request).thenThrow(error);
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
        final committed = PaymentChangeOperationFactory.makeCommitted(
          includeSale: true,
        );
        Future<PaymentChangeSaveOutcomeEntity> request() =>
            datasource.changePayments(
              params,
              save,
              customerPassword: 'test-password',
              cancelToken: token,
            );
        when(request).thenAnswer((_) async => committed);

        final result = await repository.changePayments(
          params,
          save,
          customerPassword: 'test-password',
          cancelToken: token,
        );

        expect(result, same(committed.sale));
        verify(request).called(1);
        verifyNoMoreInteractions(datasource);
      },
    );

    test('returns null for a committed save without details', () async {
      when(
        () => datasource.changePayments(params, save),
      ).thenAnswer((_) async => PaymentChangeOperationFactory.makeCommitted());
      expect(await repository.changePayments(params, save), isNull);
      verify(() => datasource.changePayments(params, save)).called(1);
    });

    for (final (description, outcome) in [
      ('rejection', PaymentChangeOperationFactory.makeRejected()),
      ('revision conflict', PaymentChangeOperationFactory.makeConflict()),
      ('unknown delivery', PaymentChangeOperationFactory.makeUnknownDelivery()),
    ]) {
      test('throws $description without retrying', () async {
        when(
          () => datasource.changePayments(params, save),
        ).thenAnswer((_) async => outcome);

        await expectLater(
          repository.changePayments(params, save),
          throwsA(same(outcome)),
        );

        verify(() => datasource.changePayments(params, save)).called(1);
        verifyNoMoreInteractions(datasource);
      });
    }
  });
}
