import 'package:celta_inventario/features/enterprise_manager/data/models/models.dart';
import 'package:celta_inventario/features/enterprise_manager/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/enterprise_manager/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'update_permissions_controller.g.dart';

@riverpod
class UpdatePermissionsController extends _$UpdatePermissionsController {
  @override
  FutureOr<void> build() {}

  Future<void> saveChanges({
    required int enterpriseId,
    required String remoteHttpUrl,
    required String? remoteHttpsUrl,
    required String? localHttpUrl,
    required String? localHttpsUrl,
    int? subEnterpriseId, // Null if it's a global change
    bool? payAllModules,
    required Map<int, bool?> changes,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final globalFlag = subEnterpriseId == null ? payAllModules : null;
      final List<UpdateModulePermissionModel> permissions = globalFlag == true
          ? const []
          : [
              for (final entry in changes.entries)
                UpdateModulePermissionModel(
                  moduleId: entry.key,
                  isEnabled: entry.value,
                  subEnterpriseId: subEnterpriseId,
                ),
            ];

      await ref
          .read(enterpriseManagerRepositoryProvider)
          .updateModulePermissions(
            enterpriseId: enterpriseId,
            payAllModules: globalFlag,
            permissions: permissions,
            remoteHttpUrl: remoteHttpUrl,
            remoteHttpsUrl: remoteHttpsUrl,
            localHttpUrl: localHttpUrl,
            localHttpsUrl: localHttpsUrl,
          );
      // After saving, invalidate the main list to show the new data
      ref.invalidate(enterpriseManagerControllerProvider);
    });
  }
}
