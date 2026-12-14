import 'package:celta_inventario/core/domain/entities/entities.dart';

abstract final class SaleMovementTestFactory {
  static EcRequestParams makeRequestParams() => const EcRequestParams(
    workingUrl: 'https://example.test',
    user: 'test-user',
    accessKey: 'test-key',
  );
}
