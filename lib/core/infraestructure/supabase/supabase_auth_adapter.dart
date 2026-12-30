import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class SupabaseAuthAdapter implements SupabaseAuthService {
  const SupabaseAuthAdapter(this._auth);
  final GoTrueClient _auth;

  SupabaseUserEntity? _toEntity(User? user) =>
      user == null ? null : SupabaseUserEntity(email: user.email);

  @override
  SupabaseUserEntity? get currentUser => _toEntity(_auth.currentUser);

  @override
  bool get hasSession => _auth.currentSession != null;

  @override
  Future<SupabaseUserEntity?> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final response = await _auth.signInWithPassword(
      email: email,
      password: password,
    );
    return _toEntity(response.user);
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> refreshSession() async {
    try {
      await _auth.refreshSession();
    } on AuthException catch (error) {
      throw SupabaseServiceException(
        statusCode: int.tryParse(error.statusCode ?? ''),
        code: error.code ?? 'authentication_error',
        message: error.message,
      );
    }
  }

  @override
  Stream<SupabaseUserEntity?> get onAuthStateChange => _auth.onAuthStateChange
      .map((event) => event.session?.user)
      // Preserve SDK user equality before projecting to email alone.
      .distinct()
      .map(_toEntity);
}
