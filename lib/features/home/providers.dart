import 'package:celta_inventario/core/providers/hive/hive.dart';
import 'package:celta_inventario/core/providers/supabase/supabase.dart';
import 'package:celta_inventario/core/providers/user_session/user_session.dart';
import 'package:celta_inventario/features/home/data/datasource/datasource.dart';
import 'package:celta_inventario/features/home/data/repository/repository.dart';
import 'package:celta_inventario/features/home/domain/repository/repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'providers.g.dart';

@riverpod
IAppFeedbackDatasource appFeedbackDatasource(Ref ref) => AppFeedbackDatasource(
  ref.watch(hiveBoxAppFeedbackProvider),
  ref.watch(userSessionDatasourceProvider),
  ref.watch(supabaseDatabaseServiceProvider),
);

@riverpod
IAppFeedbackRepository appFeedbackRepository(Ref ref) =>
    AppFeedbackRepositoryImpl(ref.watch(appFeedbackDatasourceProvider));

@riverpod
IFavoriteModulesDatasource localFavoriteModulesDatasource(Ref ref) {
  return LocalFavoriteModulesDatasource(
    ref.watch(hiveBoxFavoriteModulesProvider),
  );
}

@riverpod
IFavoriteModulesRepository localFavoriteModulesRepository(Ref ref) {
  return LocalFavoriteModulesRepositoryImpl(
    ref.watch(localFavoriteModulesDatasourceProvider),
  );
}
