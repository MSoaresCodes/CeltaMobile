import 'package:celta_inventario/features/enterprise_manager/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/enterprise_manager/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late EnterpriseManagerRepositorySpy repository;
  late ProviderContainer container;
  setUp(() {
    repository = EnterpriseManagerRepositorySpy();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        enterpriseManagerRepositoryProvider.overrideWithValue(repository),
      ],
    );
  });
  for (final empty in [true, false]) {
    test('build returns permissions unchanged for empty=$empty', () async {
      final permissions = [
        if (!empty) EntityFactory.makeEnterprisePermissionEntity(),
      ];
      when(
        repository.getAllEnterprisePermissions,
      ).thenAnswer((_) async => permissions);
      expect(
        await container.read(enterpriseManagerControllerProvider.future),
        permissions,
      );
      verify(repository.getAllEnterprisePermissions).called(1);
    });
  }
  test('build surfaces repository failures', () async {
    when(
      repository.getAllEnterprisePermissions,
    ).thenAnswer((_) async => throw StateError('offline'));
    await expectLater(
      container.read(enterpriseManagerControllerProvider.future),
      throwsStateError,
    );
  });
}
