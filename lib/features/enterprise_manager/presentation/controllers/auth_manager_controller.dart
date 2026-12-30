import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/enterprise_manager/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_manager_controller.g.dart';

@riverpod
class AuthManagerController extends _$AuthManagerController {
  @override
  FutureOr<void> build() {}

  Future<SupabaseUserEntity?> login(String email, String password) async {
    state = const AsyncValue.loading();

    SupabaseUserEntity? user;

    final result = await AsyncValue.guard<void>(() async {
      final repository = ref.read(authManagerRepositoryProvider);

      user = await repository.login(email, password);
    });

    if (ref.mounted) state = result;
    return user;
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard<void>(() async {
      await ref.read(authManagerRepositoryProvider).logout();
    });
    if (ref.mounted) state = result;
  }
}
