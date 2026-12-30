import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/enterprise_manager/data/datasource/datasource.dart';

class AuthManagerDatasource implements IAuthManagerDatasource {
  final SupabaseAuthService supabase;

  const AuthManagerDatasource(this.supabase);

  @override
  SupabaseUserEntity? getCurrentUser() {
    return supabase.currentUser;
  }

  @override
  Future<SupabaseUserEntity?> login(String email, String password) {
    return supabase.signInWithPassword(email: email, password: password);
  }

  @override
  Future<void> logout() {
    return supabase.signOut();
  }

  @override
  Stream<SupabaseUserEntity?> get onAuthStateChange =>
      supabase.onAuthStateChange;
}
