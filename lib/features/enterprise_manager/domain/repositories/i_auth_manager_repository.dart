import 'package:celta_inventario/core/domain/entities/entities.dart';

abstract class IAuthManagerRepository {
  Future<SupabaseUserEntity?> login(String email, String password);
  Future<void> logout();
  Stream<SupabaseUserEntity?> get onAuthStateChange;
  SupabaseUserEntity? getCurrentUser();
}
