import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/infraestructure/infrastructure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'supabase.g.dart';

@Riverpod(keepAlive: true)
SupabaseClient _supabaseClient(Ref ref) {
  return Supabase.instance.client;
}

@Riverpod(keepAlive: true)
SupabaseDatabaseService supabaseDatabaseService(Ref ref) =>
    SupabaseDatabaseAdapter(ref.watch(_supabaseClientProvider));

@Riverpod(keepAlive: true)
SupabaseAuthService supabaseAuthService(Ref ref) =>
    SupabaseAuthAdapter(ref.watch(_supabaseClientProvider).auth);

@Riverpod(keepAlive: true)
SupabaseStorageService supabaseStorageService(Ref ref) =>
    SupabaseStorageAdapter(ref.watch(_supabaseClientProvider).storage);

@Riverpod(keepAlive: true)
SupabaseFunctionsService supabaseFunctionsService(Ref ref) =>
    SupabaseFunctionsAdapter(ref.watch(_supabaseClientProvider).functions);
