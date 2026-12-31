import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/data/models/models.dart';

abstract interface class IEcSearchProductsDatasource {
  Future<ProductPageModel> search({
    required EcRequestParams params,
    required ProductSearchParams searchParams,
    CancelToken? cancelToken,
  });
  Future<ProductDetailsModel> loadDetails({
    required EcRequestParams params,
    required ProductDetailsParams detailsParams,
    CancelToken? cancelToken,
  });
}
