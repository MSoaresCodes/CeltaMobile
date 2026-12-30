import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/enterprise_manager/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_manager_state_controller.g.dart';

@riverpod
Stream<SupabaseUserEntity?> authManagerState(Ref ref) {
  return ref.watch(authManagerRepositoryProvider).onAuthStateChange;
}
