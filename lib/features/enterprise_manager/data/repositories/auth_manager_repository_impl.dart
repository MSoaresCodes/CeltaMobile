import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/enterprise_manager/data/datasource/datasource.dart';
import 'package:celta_inventario/features/enterprise_manager/domain/repositories/repositories.dart';

class AuthManagerRepositoryImpl implements IAuthManagerRepository {
  final IAuthManagerDatasource dataSource;

  AuthManagerRepositoryImpl(this.dataSource);

  @override
  SupabaseUserEntity? getCurrentUser() {
    return dataSource.getCurrentUser();
  }

  @override
  Future<SupabaseUserEntity?> login(String email, String password) {
    return dataSource.login(email, password);
  }

  @override
  Future<void> logout() {
    return dataSource.logout();
  }

  @override
  Stream<SupabaseUserEntity?> get onAuthStateChange {
    return dataSource.onAuthStateChange;
  }
}
