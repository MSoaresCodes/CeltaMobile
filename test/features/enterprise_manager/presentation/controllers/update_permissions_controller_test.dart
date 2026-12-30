import 'package:celta_inventario/features/enterprise_manager/data/models/models.dart';
import 'package:celta_inventario/features/enterprise_manager/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/enterprise_manager/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

UpdateModulePermissionModel makePermission(
  int id,
  bool? enabled, {
  int? branch,
}) => UpdateModulePermissionModel(
  moduleId: id,
  isEnabled: enabled,
  subEnterpriseId: branch,
);

void main() {
  final provider = updatePermissionsControllerProvider;
  late EnterpriseManagerRepositorySpy repository;
  late ProviderContainer container;

  setUp(() async {
    repository = EnterpriseManagerRepositorySpy();
    container = ProviderContainer(
      overrides: [
        enterpriseManagerRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
  });

  Future<void> checkSave({
    required bool? flag,
    required List<UpdateModulePermissionModel> expected,
    int? branch,
    Map<int, bool?> changes = const {1: true, 2: false},
    Exception? failure,
  }) async {
    final enterprise = EntityFactory.makeEnterprisePermissionEntity();
    Future<void> update() => repository.updateModulePermissions(
      enterpriseId: enterprise.id,
      remoteHttpUrl: enterprise.remoteHttpUrl!,
      remoteHttpsUrl: enterprise.remoteHttpsUrl,
      localHttpUrl: enterprise.localHttpUrl,
      localHttpsUrl: enterprise.localHttpsUrl,
      payAllModules: branch == null ? flag : null,
      permissions: expected,
    );
    when(update).thenAnswer((_) async {
      if (failure != null) throw failure;
    });
    await container
        .read(provider.notifier)
        .saveChanges(
          enterpriseId: enterprise.id,
          remoteHttpUrl: enterprise.remoteHttpUrl!,
          remoteHttpsUrl: enterprise.remoteHttpsUrl,
          localHttpUrl: enterprise.localHttpUrl,
          localHttpsUrl: enterprise.localHttpsUrl,
          subEnterpriseId: branch,
          payAllModules: flag,
          changes: changes,
        );
    verify(update).called(1);
    verifyNoMoreInteractions(repository);
    expect(container.read(provider).error, failure);
    expect(container.read(provider).isLoading, isFalse);
  }

  group('saveChanges', () {
    test(
      'enables all modules without overwriting individual edits',
      () => checkSave(flag: true, expected: const []),
    );
    test(
      'disables all-module access and saves individual edits',
      () => checkSave(
        flag: false,
        expected: [makePermission(1, true), makePermission(2, false)],
      ),
    );
    test(
      'saves the flag even without module edits',
      () => checkSave(flag: false, changes: const {}, expected: const []),
    );
    for (final flag in <bool?>[null, true]) {
      test(
        'preserves branch overrides and inheritance with input flag $flag',
        () => checkSave(
          flag: flag,
          branch: 7,
          changes: const {1: false, 2: null},
          expected: [
            makePermission(1, false, branch: 7),
            makePermission(2, null, branch: 7),
          ],
        ),
      );
    }
    test(
      'exposes repository failures',
      () => checkSave(
        flag: true,
        expected: const [],
        failure: Exception('Save failed'),
      ),
    );
  });
}
