import 'package:celta_inventario/core/data/datasource/products/products.dart';
import 'package:celta_inventario/core/data/repositories/products/products.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/domain/repositories/products/products.dart';
import 'package:celta_inventario/core/presentation/controllers/user_session/user_session.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/core/providers/http/http.dart';
import 'package:celta_inventario/core/providers/soap/soap.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'products.g.dart';

@riverpod
ISoapGetProductsJsonDatasource soapGetProductsJsonDatasource(Ref ref) {
  return SoapGetProductsJsonDatasource(ref.watch(soapRequestProvider));
}

@riverpod
ISoapInventoryLoadProductsDatasource soapInventoryLoadProductsDatasource(
  Ref ref,
) {
  return SoapInventoryLoadProductsDatasource(ref.watch(soapRequestProvider));
}

@riverpod
ISoapLoadProductByRequestTypeDatasource soapLoadProductByRequestTypeDatasource(
  Ref ref,
) {
  return SoapLoadProductByRequestTypeDatasource(ref.watch(soapRequestProvider));
}

@riverpod
ISoapReceiptLoadProductsDatasource soapReceiptLoadProductsDatasource(Ref ref) {
  return SoapReceiptLoadProductsDatasource(ref.watch(soapRequestProvider));
}

@riverpod
ISoapLoadProductsRepository soapLoadProductsRepository(Ref ref) {
  return SoapLoadProductsRepositoryImpl(
    ref.watch(soapGetProductsJsonDatasourceProvider),
    ref.watch(soapInventoryLoadProductsDatasourceProvider),
    ref.watch(soapLoadProductByRequestTypeDatasourceProvider),
    ref.watch(soapReceiptLoadProductsDatasourceProvider),
  );
}

@riverpod
IEcGetShallowProductsDatasource ecGetShallowProductsDatasource(Ref ref) {
  return EcGetShallowProductsDatasource(ref.watch(httpClientProvider));
}

@riverpod
IEcGetShallowProductsRepository ecGetShallowProductsRepository(Ref ref) {
  return EcGetShallowProductsRepositoryImpl(
    ref.watch(ecGetShallowProductsDatasourceProvider),
  );
}

@riverpod
IEcSearchProductsDatasource ecSearchProductsDatasource(Ref ref) =>
    EcSearchProductsDatasource(ref.watch(httpClientProvider));

@riverpod
ILoadProductsRepository loadProductsRepository(Ref ref) =>
    LoadProductsRepositoryImpl(ref.watch(ecSearchProductsDatasourceProvider));

@riverpod
Future<EcRequestParams> productSearchRequestParams(
  Ref ref, {
  int actualPage = 1,
  int recordsByPage = 30,
}) async {
  final active = ref.watch(userSessionProvider.future);
  final validated = ref.watch(
    ecRequestParamsProvider(
      actualPage: actualPage,
      recordsByPage: recordsByPage,
    ).future,
  );
  final (session, params) = await (active, validated).wait;
  if (session == null ||
      session.user.name != params.user ||
      session.user.AccessKey != params.accessKey ||
      session.user.CrossIdentity_Usuario != params.crossIdentity) {
    throw BsError.localized(CoreFailure.invalidSession);
  }
  return params;
}
