import 'package:celta_inventario/core/providers/http/http.dart';
import 'package:celta_inventario/features/validity/data/datasource/datasource.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'providers.g.dart';

@riverpod
IEcValidityDatasource ecValidityDatasource(Ref ref) {
  return EcValidityDatasource(ref.watch(httpClientProvider));
}
