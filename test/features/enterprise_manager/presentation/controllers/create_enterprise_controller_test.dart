import 'package:celta_inventario/features/enterprise_manager/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/enterprise_manager/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  for (final fails in [false, true]) {
    test(
      'createEnterprise forwards null optional URLs once and records failure=$fails',
      () async {
        final repository = EnterpriseManagerRepositorySpy();
        final container = ProviderContainer.test(
          retry: (_, _) => null,
          overrides: [
            enterpriseManagerRepositoryProvider.overrideWithValue(repository),
          ],
        );
        final error = StateError('offline');
        Future<void> request() => repository.createEnterprise(
          enterpriseName: 'test',
          remoteHttpUrl: 'http://example.invalid',
          remoteHttpsUrl: null,
          localHttpUrl: null,
          localHttpsUrl: null,
          userName: 'operator',
          password: 'test',
        );
        when(request).thenAnswer((_) async {
          if (fails) throw error;
        });
        final provider = createEnterpriseControllerProvider;
        container.listen(provider, (_, _) {});
        await container.read(provider.future);
        await container
            .read(provider.notifier)
            .createEnterprise(
              enterpriseName: 'test',
              remoteHttpUrl: 'http://example.invalid',
              remoteHttpsUrl: null,
              localHttpUrl: null,
              localHttpsUrl: null,
              userName: 'operator',
              password: 'test',
            );
        await container.pump();
        expect(container.read(provider).error, fails ? same(error) : isNull);
        verify(request).called(1);
      },
    );
  }
}
