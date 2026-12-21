import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../domain/entities/payment_change/payment_change_context_factory.dart';
import '../context_json_fixtures.dart';

void main() {
  test('ERP-only payments keep the sale blocked', () {
    final json = Map.of(blockedContextJson)
      ..['reason'] = 'RequiresErpValidation';
    final context = PaymentChangeContextModel.fromJson(json);
    expect(context.eligible, isFalse);
    expect(context.reason, PaymentChangeBlockReason.requiresErpValidation);
  });

  test('eligible context round-trips using the implemented Commerce keys', () {
    final entity = PaymentChangeContextFactory.makeEligible();
    final model = PaymentChangeContextModel.fromJson(eligibleContextJson);

    expect(model.toEntity(), entity);
    expect(model.fiscalDocumentTypeDescription, 'Sales');
    expect(model.netAmountInCents, 4190);
    expect(model.toJson(), eligibleContextJson);
    expect(
      PaymentChangeContextModel.fromEntity(entity).toJson(),
      eligibleContextJson,
    );
  });

  test('omitted covenant and adjustments stay nullable', () {
    final json = Map.of(eligibleContextJson)
      ..remove('covenantId')
      ..remove('discount');
    final model = PaymentChangeContextModel.fromJson(json);

    expect(model.covenantId, isNull);
    expect(model.discount, isNull);
    expect(model.surcharge, isNull);
    expect(model.toJson(), json);
  });

  test('blocked context round-trips with identity and reason alone', () {
    final entity = PaymentChangeContextFactory.makeBlocked();
    final model = PaymentChangeContextModel.fromJson(blockedContextJson);

    expect(model.toEntity(), entity);
    expect(model.toJson(), blockedContextJson);
    expect(
      PaymentChangeContextModel.fromEntity(entity).toJson(),
      blockedContextJson,
    );
  });

  test('unknown block reasons keep the context blocked', () {
    final json = Map.of(blockedContextJson)..['reason'] = 'FutureReason';
    final model = PaymentChangeContextModel.fromJson(json);

    expect(model.eligible, isFalse);
    expect(model.reason, PaymentChangeBlockReason.unknown);
  });

  test('eligible context requires the fields needed by the editor', () {
    for (final field in const [
      'revision',
      'customer',
      'canChangeCustomer',
      'covenants',
      'fiscalDocumentTypeDescription',
      'netAmountInCents',
      'groups',
      'defaultPaymentMethods',
      'installmentPaymentMethods',
      'conditions',
    ]) {
      final json = Map.of(eligibleContextJson)..remove(field);
      expect(
        () => PaymentChangeContextModel.fromJson(json),
        throwsA(isA<TypeError>()),
        reason: 'Missing $field',
      );
    }
  });
}
