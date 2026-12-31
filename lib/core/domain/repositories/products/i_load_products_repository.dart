import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';

abstract interface class ILoadProductsRepository {
  Future<ProductPageEntity> search({
    required EcRequestParams params,
    required ProductSearchParams searchParams,
    CancelToken? cancelToken,
  });
  Future<ProductDetailsEntity> loadDetails({
    required EcRequestParams params,
    required ProductDetailsParams detailsParams,
    CancelToken? cancelToken,
  });
}
