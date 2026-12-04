import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:faker/faker.dart';

class ValidityEntityFactory {
  static DateTime makeDate({int day = 3}) => DateTime.utc(2026, 12, day, 3);

  static BSFValidityProductEntity makeProduct({int packingCode = 8}) =>
      BSFValidityProductEntity(
        code: 4,
        productPackingCode: packingCode,
        name: 'Milk',
        packingDescription: packingCode == 8 ? 'Bottle' : 'Case',
      );

  static BSFValidityRecordEntity makeRecord({
    int packingCode = 8,
    int enterpriseCode = 25,
  }) => BSFValidityRecordEntity(
    code: 15,
    enterpriseCode: enterpriseCode,
    productCode: 4,
    productPackingCode: packingCode,
    validityDate: makeDate(day: 2),
    quantity: 0.125,
    observations: 'Counted',
    plu:
        '${faker.randomGenerator.numberOfLength(5)}-${faker.randomGenerator.integer(9)}',
    updateDate: DateTime.utc(2026, 12, 3, 14),
    userCode: 31,
    product: makeProduct(packingCode: packingCode),
  );

  static BSFValidityInsertRowEntity makeInsert({
    int day = 3,
    double quantity = 0.125,
    int packingCode = 8,
    String? observations,
  }) => BSFValidityInsertRowEntity(
    productCode: 4,
    productPackingCode: packingCode,
    validityDate: makeDate(day: day),
    quantity: quantity,
    observations: observations,
  );

  static BSFValidityInsertRequestEntity makeInsertRequest() =>
      BSFValidityInsertRequestEntity(
        enterpriseCode: 25,
        rows: [
          makeInsert(),
          makeInsert(
            day: 4,
            quantity: 2.5,
            packingCode: 9,
            observations: 'Counted',
          ),
        ],
      );

  static BSFValidityUpdateRequestEntity makeUpdateRequest() =>
      BSFValidityUpdateRequestEntity(
        enterpriseCode: 25,
        rows: [makeUpdate(record: makeRecord())],
      );

  static BSFValidityUpdateRowEntity makeUpdate({
    required BSFValidityRecordEntity record,
    int day = 3,
    double quantity = 0.125,
  }) => BSFValidityUpdateRowEntity(
    code: record.code,
    validityDate: makeDate(day: day),
    quantity: quantity,
  );

  static BSFValiditySearchCriteriaEntity makeSearch(
    List<int> packingCodes, {
    int enterpriseCode = 25,
    bool omitInitialDate = false,
    bool omitFinalDate = false,
  }) => BSFValiditySearchCriteriaEntity(
    enterpriseCode: enterpriseCode,
    productPackingCodes: packingCodes,
    initialValidityDate: omitInitialDate ? null : makeDate(),
    finalValidityDate: omitFinalDate ? null : makeDate(),
  );

  static BSFValidityDeleteGroupEntity makeDeletion({
    int enterpriseCode = 25,
    int packingCode = 8,
  }) => BSFValidityDeleteGroupEntity(
    enterpriseCode: enterpriseCode,
    productPackingCode: packingCode,
  );
}
