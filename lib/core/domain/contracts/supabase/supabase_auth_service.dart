import 'package:celta_inventario/core/domain/entities/entities.dart';

abstract interface class SupabaseAuthService {
  SupabaseUserEntity? get currentUser;
  bool get hasSession;
  Future<SupabaseUserEntity?> signInWithPassword({
    required String email,
    required String password,
  });
  Future<void> signOut();
  Future<void> refreshSession();
  Stream<SupabaseUserEntity?> get onAuthStateChange;
}
