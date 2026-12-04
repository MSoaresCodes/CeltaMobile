import 'package:celta_inventario/features/validity/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../domain/entities/entities.dart';

void main() {
  test('record round-trips nested product, expiry and audit timestamp', () {
    final entity = ValidityEntityFactory.makeRecord();
    final fixture = <Object?, Object?>{
      'code': 15,
      'plu': entity.plu,
      'enterpriseCode': 25,
      'productCode': 4,
      'productPackingCode': 8,
      'validityDate': '2026-12-02T03:00:00.000Z',
      'quantity': 0.125,
      'observations': 'Counted',
      'updateDate': '2026-12-03T14:00:00.000Z',
      'userCode': 31,
      'product': <Object?, Object?>{
        'code': 4,
        'productPackingCode': 8,
        'name': 'Milk',
        'packingDescription': 'Bottle',
      },
    };

    final decoded = BSFValidityRecordModel.fromJson(fixture);
    expect(decoded.product, isA<BSFValidityProductModel>());
    expect(decoded.toEntity(), entity);
    expect(BSFValidityRecordModel.fromEntity(entity).toJson(), fixture);

    fixture.remove('observations');
    fixture['updateDate'] = '2026-12-03T00:30:00+03:00';
    fixture['quantity'] = 1;
    final model = BSFValidityRecordModel.fromJson(fixture);

    expect(model.observations, isNull);
    expect(model.quantity, 1.0);
    expect(model.updateDate, DateTime.utc(2026, 12, 2, 21, 30));
    expect(model.toJson()['validityDate'], '2026-12-02T03:00:00.000Z');
    expect(model.toJson(), isNot(contains('observations')));
  });

  test('search round-trips a same-day range for two packings', () {
    const fixture = {
      'enterpriseCode': 25,
      'productPackingCodes': [8, 9],
      'initialValidityDate': '2026-12-03T03:00:00.000Z',
      'finalValidityDate': '2026-12-03T03:00:00.000Z',
    };

    final entity = ValidityEntityFactory.makeSearch([8, 9]);
    expect(BSFValiditySearchCriteriaModel.fromJson(fixture).toEntity(), entity);
    expect(BSFValiditySearchCriteriaModel.fromEntity(entity).toJson(), fixture);
  });

  test('search accepts omitted filters and a single date boundary', () {
    const enterpriseOnly = {'enterpriseCode': 25};
    final entity = BSFValiditySearchCriteriaModel.fromJson(
      enterpriseOnly,
    ).toEntity();

    expect(entity.productPackingCodes, isNull);
    expect(entity.initialValidityDate, isNull);
    expect(entity.finalValidityDate, isNull);
    expect(
      BSFValiditySearchCriteriaModel.fromEntity(entity).toJson(),
      enterpriseOnly,
    );

    const upperBound = {
      ...enterpriseOnly,
      'finalValidityDate': '2026-12-03T03:00:00.000Z',
    };
    final model = BSFValiditySearchCriteriaModel.fromJson(upperBound);

    expect(model.initialValidityDate, isNull);
    expect(model.finalValidityDate, ValidityEntityFactory.makeDate());
    expect(model.toJson(), upperBound);
  });

  test('insert request round-trips product and packing per row', () {
    const fixture = {
      'enterpriseCode': 25,
      'rows': [
        {
          'productCode': 4,
          'productPackingCode': 8,
          'validityDate': '2026-12-03T03:00:00.000Z',
          'quantity': 0.125,
        },
        {
          'productCode': 4,
          'productPackingCode': 9,
          'validityDate': '2026-12-04T03:00:00.000Z',
          'quantity': 2.5,
          'observations': 'Counted',
        },
      ],
    };

    final entity = ValidityEntityFactory.makeInsertRequest();
    final decoded = BSFValidityInsertRequestModel.fromJson(fixture);
    expect(decoded.rows, everyElement(isA<BSFValidityInsertRowModel>()));
    expect(decoded.toEntity(), entity);
    expect(BSFValidityInsertRequestModel.fromEntity(entity).toJson(), fixture);
  });

  test('update request round-trips rows identified by validity code', () {
    const fixture = {
      'enterpriseCode': 25,
      'rows': [
        {
          'code': 15,
          'validityDate': '2026-12-03T03:00:00.000Z',
          'quantity': 0.125,
        },
      ],
    };

    final entity = ValidityEntityFactory.makeUpdateRequest();
    final decoded = BSFValidityUpdateRequestModel.fromJson(fixture);
    expect(decoded.rows, everyElement(isA<BSFValidityUpdateRowModel>()));
    expect(decoded.toEntity(), entity);
    expect(BSFValidityUpdateRequestModel.fromEntity(entity).toJson(), fixture);
  });

  test('expiry accepts a timestamp with the Brasília offset', () {
    BSFValidityUpdateRowModel decodeRow(String date) =>
        BSFValidityUpdateRowModel.fromJson({
          'code': 15,
          'validityDate': date,
          'quantity': 1,
        });

    final model = decodeRow('2026-12-03T00:00:00-03:00');
    expect(model.validityDate, DateTime.utc(2026, 12, 3, 3));
    expect(model.toJson()['validityDate'], '2026-12-03T03:00:00.000Z');
  });
}
