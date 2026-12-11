import 'package:celta_inventario/core/presentation/controllers/user_session/user_session.dart';
import 'package:celta_inventario/core/providers/soap/soap.dart';
import 'package:celta_inventario/features/adjust_sale_price/data/datasource/datasource.dart';
import 'package:celta_inventario/features/adjust_sale_price/data/repositories/repositories.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/repositories/repositories.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'providers.g.dart';

@riverpod
ISoapAdjustSalePriceDatasource soapAdjustSalePriceDatasource(Ref ref) {
  return SoapAdjustSalePriceDatasource(
    soapRequest: ref.watch(soapRequestProvider),
  );
}

@riverpod
ISoapAdjustSalePriceRepository soapAdjustSalePriceRepository(Ref ref) {
  return SoapAdjustSalePriceRepositoryImpl(
    soapAdjustSalePriceDatasource: ref.watch(
      soapAdjustSalePriceDatasourceProvider,
    ),
  );
}

@riverpod
ISoapGetPriceSchedulesDatasource soapGetPriceSchedulesDatasource(Ref ref) {
  return SoapGetPriceSchedulesDatasource(
    soapRequest: ref.watch(soapRequestProvider),
  );
}

@riverpod
ISoapGetPriceSchedulesRepository soapGetPriceSchedulesRepository(Ref ref) {
  return SoapGetPriceSchedulesRepositoryImpl(
    soapGetPriceSchedulesDatasource: ref.watch(
      soapGetPriceSchedulesDatasourceProvider,
    ),
  );
}

@riverpod
ISoapGetPriceTablesDatasource soapGetPriceTablesDatasource(Ref ref) {
  return SoapGetPriceTablesDatasource(
    soapRequest: ref.watch(soapRequestProvider),
  );
}

@riverpod
ISoapGetPriceTablesRepository soapGetPriceTablesRepository(Ref ref) {
  return SoapGetPriceTablesRepositoryImpl(
    datasource: ref.watch(soapGetPriceTablesDatasourceProvider),
  );
}

@riverpod
Future<List<BSFPriceTableEntity>> adjustSalePriceCatalog(
  Ref ref,
  int enterpriseCode,
) async {
  ref.cache(const Duration(minutes: 5).inSeconds);
  final repository = ref.watch(soapGetPriceTablesRepositoryProvider);
  final session = await ref.watch(validatedUserSessionProvider.future);
  return repository.getPriceTables(
    workingUrl: session!.enterprise!.workingUrl!,
    crossIdentity: session.user.CrossIdentity_Usuario!,
    enterpriseCode: enterpriseCode,
  );
}
