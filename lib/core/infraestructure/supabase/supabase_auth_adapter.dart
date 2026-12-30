import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/infraestructure/supabase/supabase.dart';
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
  }) => runSupabaseRequest(() async {
    final response = await _auth.signInWithPassword(
      email: email,
      password: password,
    );
    return _toEntity(response.user);
  });

  @override
  Future<void> signOut() => runSupabaseRequest(_auth.signOut);

  @override
  Future<void> refreshSession() => runSupabaseRequest(() async {
    await _auth.refreshSession();
  });

  @override
  Stream<SupabaseUserEntity?> get onAuthStateChange => _auth.onAuthStateChange
      .handleError(throwSupabaseError)
      .map((event) => event.session?.user)
      // Preserve SDK user equality before projecting to email alone.
      .distinct()
      .map(_toEntity);
}
