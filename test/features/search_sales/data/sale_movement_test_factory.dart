import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

abstract final class SaleMovementTestFactory {
  static SaleMovementQuery makeDetailsQuery({int? movementId}) =>
      SaleMovementQuery.details(
        enterpriseId: 3,
        billingDay: DateTime(2026, 11, 18),
        documentNumber: '123',
        movementId: movementId,
      );

  static SaleMovementQuery makeDailyQuery({int page = 1}) =>
      SaleMovementQuery.daily(
        enterpriseId: 3,
        billingDay: DateTime(2026, 11, 18),
        documentNumber: '123',
        page: page,
        cancelled: true,
      );

  static EcRequestParams makeRequestParams({String? crossIdentity}) =>
      EcRequestParams(
        workingUrl: 'https://example.test',
        user: 'test-user',
        accessKey: 'test-key',
        crossIdentity: crossIdentity,
      );

  static SaleMovementItemEntity makeDetailsItem({
    int? id = 18,
    double? totalLiquid,
    int? enterpriseId = 3,
  }) => SaleMovementItemEntity(
    id: id,
    enterpriseId: enterpriseId,
    documentNumber: '123',
    fiscalNoteTypeId: null,
    sellerId: null,
    cashierNumber: null,
    motiveCancellation: null,
    userCancellation: null,
    dateHourOfBilling: null,
    dateHourOfCancellation: null,
    totalLiquid: totalLiquid,
    isCancelled: false,
    fiscalNoteType: null,
    customer: null,
    seller: null,
    products: null,
    paymentFinalizations: null,
  );

  static SaleMovementEntity makeDetailsPage(
    List<SaleMovementItemEntity> items, {
    int? totalRecords,
  }) => SaleMovementEntity(
    totalRecords: totalRecords ?? items.length,
    recordsByPage: 100,
    recordsOnThisPage: items.length,
    totalPages: ((totalRecords ?? items.length) / 100).ceil(),
    actualPage: 1,
    collection: items,
  );
}
