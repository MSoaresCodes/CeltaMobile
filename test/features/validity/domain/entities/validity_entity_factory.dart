import 'package:celta_inventario/features/validity/domain/entities/entities.dart';

class ValidityEntityFactory {
  static ValidityDate makeDate({int day = 3}) => ValidityDate(2026, 12, day);

  static BSFValidityProductEntity makeProduct({int packingCode = 8}) =>
      BSFValidityProductEntity(
        code: 4,
        productPackingCode: packingCode,
        name: 'Milk',
        packingDescription: packingCode == 8 ? 'Bottle' : 'Case',
      );

  static BSFValidityRecordEntity makeRecord({int packingCode = 8}) =>
      BSFValidityRecordEntity(
        code: 15,
        enterpriseCode: 25,
        productCode: 4,
        productPackingCode: packingCode,
        validityDate: makeDate(day: 2),
        quantity: 0.125,
        observations: 'Counted',
        updateDate: DateTime.utc(2026, 12, 3, 14),
        userCode: 31,
        product: makeProduct(packingCode: packingCode),
      );

  static BSFValidityInsertRowEntity makeInsert({
    int day = 3,
    double quantity = 0.125,
  }) => BSFValidityInsertRowEntity(
    productCode: 4,
    productPackingCode: 8,
    validityDate: makeDate(day: day),
    quantity: quantity,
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

  static BSFValiditySearchCriteriaEntity makeSearch(List<int> packingCodes) =>
      BSFValiditySearchCriteriaEntity(
        enterpriseCode: 25,
        productPackingCodes: packingCodes,
        initialValidityDate: makeDate(),
        finalValidityDate: makeDate(),
      );

  static BSFValidityDeleteGroupEntity makeDeletion({
    int enterpriseCode = 25,
    int packingCode = 8,
  }) => BSFValidityDeleteGroupEntity(
    enterpriseCode: enterpriseCode,
    productPackingCode: packingCode,
  );
}
