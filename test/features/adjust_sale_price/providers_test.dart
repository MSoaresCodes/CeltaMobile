import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/presentation/controllers/user_session/user_session.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/repositories/repositories.dart';
import 'package:celta_inventario/features/adjust_sale_price/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks/mocks.dart';

class _Repository extends Mock implements ISoapGetPriceTablesRepository {}

void main() {
  test(
    'catalog shares requests across consumers and reloads for enterprise or session changes',
    () async {
      final repository = _Repository();
      const workingUrl = 'https://example.test';
      final firstSession = UserSessionModel.fromEntity(
        EntityFactory.makeUserSessionEntity(),
      );
      final secondSession = UserSessionModel.fromEntity(
        EntityFactory.makeUserSessionEntity(),
      );
      UserSessionModel validated(UserSessionModel session) => UserSessionModel(
        user: session.user,
        enterprise: SupabaseEnterpriseModel.fromEntity(
          session.enterprise!.toEntity(),
          workingUrl: workingUrl,
        ),
      );

      var session = validated(firstSession);
      final firstIdentity = firstSession.user.CrossIdentity_Usuario!;
      final secondIdentity = secondSession.user.CrossIdentity_Usuario!;
      when(
        () => repository.getPriceTables(
          workingUrl: workingUrl,
          crossIdentity: firstIdentity,
          enterpriseCode: 42,
        ),
      ).thenAnswer((_) async => []);
      when(
        () => repository.getPriceTables(
          workingUrl: workingUrl,
          crossIdentity: firstIdentity,
          enterpriseCode: 43,
        ),
      ).thenAnswer((_) async => []);
      when(
        () => repository.getPriceTables(
          workingUrl: workingUrl,
          crossIdentity: secondIdentity,
          enterpriseCode: 42,
        ),
      ).thenAnswer((_) async => []);

      final container = ProviderContainer.test(
        overrides: [
          validatedUserSessionProvider.overrideWithBuild((_, _) => session),
          soapGetPriceTablesRepositoryProvider.overrideWithValue(repository),
        ],
      );
      final catalog = adjustSalePriceCatalogProvider(42);
      final search = container.listen(catalog, (_, _) {});
      await container.read(catalog.future);
      final detail = container.listen(catalog, (_, _) {});
      await container.read(catalog.future);
      search.close();
      detail.close();
      await container.pump();
      container.listen(catalog, (_, _) {});
      await container.read(catalog.future);
      verify(
        () => repository.getPriceTables(
          workingUrl: workingUrl,
          crossIdentity: firstIdentity,
          enterpriseCode: 42,
        ),
      ).called(1);

      await container.read(adjustSalePriceCatalogProvider(43).future);
      verify(
        () => repository.getPriceTables(
          workingUrl: workingUrl,
          crossIdentity: firstIdentity,
          enterpriseCode: 43,
        ),
      ).called(1);

      session = validated(secondSession);
      container.invalidate(validatedUserSessionProvider);
      await container.read(catalog.future);
      verify(
        () => repository.getPriceTables(
          workingUrl: workingUrl,
          crossIdentity: secondIdentity,
          enterpriseCode: 42,
        ),
      ).called(1);
    },
  );
}
