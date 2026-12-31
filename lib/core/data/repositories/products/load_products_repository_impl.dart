import 'package:celta_inventario/core/data/datasource/products/products.dart';
import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/domain/repositories/products/products.dart';

class LoadProductsRepositoryImpl implements ILoadProductsRepository {
  final IEcSearchProductsDatasource datasource;
  LoadProductsRepositoryImpl(this.datasource);
  @override
  Future<ProductPageEntity> search({
    required EcRequestParams params,
    required ProductSearchParams searchParams,
    CancelToken? cancelToken,
  }) async {
    final page = await datasource.search(
      params: params,
      searchParams: searchParams,
      cancelToken: cancelToken,
    );
    if (page.actualPage != params.actualPage ||
        page.recordsByPage != params.recordsByPage) {
      throw BsError.localized(CoreFailure.invalidResponseStructure);
    }
    return page.toEntity();
  }

  @override
  Future<ProductDetailsEntity> loadDetails({
    required EcRequestParams params,
    required ProductDetailsParams detailsParams,
    CancelToken? cancelToken,
  }) async {
    final details = await datasource.loadDetails(
      params: params,
      detailsParams: detailsParams,
      cancelToken: cancelToken,
    );
    if (details.identity != detailsParams.identity) {
      throw BsError.localized(CoreFailure.invalidResponseStructure);
    }
    return details.toEntity();
  }
}
