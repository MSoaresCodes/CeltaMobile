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
}
