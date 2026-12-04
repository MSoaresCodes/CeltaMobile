import 'dart:async';

import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/presentation/controllers/user_session/user_session.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/core/providers/enterprise/enterprise.dart';
import 'package:celta_inventario/core/providers/resource/resource.dart';
import 'package:celta_inventario/features/validity/domain/repository/repository.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/validity/providers.dart';
import 'package:celta_inventario/localization/localization.dart';
import 'package:celta_inventario/routing/routes/routes.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../features/validity/domain/entities/entities.dart';
import '../../../mocks/mocks.dart';

class _ValidityRepositoryMock extends Mock implements IEcValidityRepository {}

void main() {
  const enterpriseCode = 42;
  final sessionEntity = EntityFactory.makeUserSessionEntity();
  final session = UserSessionModel.fromEntity(sessionEntity);
  final params = EntityFactory.makeEcRequestParams();
  final criteria = ValidityEntityFactory.makeSearch(
    [],
    enterpriseCode: enterpriseCode,
  );
  late SoapResourceRepositorySpy permissions;
  late _ValidityRepositoryMock repository;
  late ProviderContainer container;
  late GoRouter router;

  setUpAll(() {
    registerFallbackValue(BsResource.validity);
    registerFallbackValue(BsRoutine.generic);
  });

  setUp(() {
    final enterpriseRepository = EnterpriseRepositorySpy();
    when(
      () => enterpriseRepository.getEnabledModulesByEnterpriseName(
        session.enterprise!.name,
      ),
    ).thenAnswer((_) async => []);
    permissions = SoapResourceRepositorySpy();
    repository = _ValidityRepositoryMock();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        userSessionProvider.overrideWith(() => FakeUserSession(session)),
        validatedUserSessionProvider.overrideWith(
          () => FakeValidatedUserSession(session),
        ),
        enterpriseRepositoryProvider.overrideWithValue(enterpriseRepository),
        soapResourceRepositoryProvider.overrideWithValue(permissions),
        ecValidityRepositoryProvider.overrideWithValue(repository),
        ecRequestParamsProvider().overrideWith((ref) => params),
      ],
    );
    when(
      () => repository.search(params: params, criteria: criteria),
    ).thenAnswer((_) async => []);
  });

  Future<bool> permission(BsResource resource) => permissions.canAccessResource(
    resource: resource,
    routine: BsRoutine.generic,
    workingUrl: session.enterprise!.workingUrl!,
    crossIdentity: session.user.CrossIdentity_Usuario!,
  );

  Future<void> open(WidgetTester tester, String location) async {
    router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/home',
          name: Routes.home.name,
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => container
                  .read(tryAccessModuleControllerProvider.notifier)
                  .tryAccess(
                    context: context,
                    route: Routes.validity,
                    enterpriseCode: enterpriseCode,
                    module: Modules.searchProducts,
                    pathParameters: {'enterpriseCode': '$enterpriseCode'},
                  ),
              child: const Text('Open Validity'),
            ),
          ),
          routes: [
            validityRoute(
              pageBuilder: (_, code) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  container
                      .read(validitySearchControllerProvider.notifier)
                      .search(
                        ValidityEntityFactory.makeSearch(
                          [],
                          enterpriseCode: code,
                        ),
                      );
                });
                return Consumer(
                  builder: (_, ref, _) {
                    ref.watch(validitySearchControllerProvider);
                    return Scaffold(body: Text('Validity for $code'));
                  },
                );
              },
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
        ),
      ),
    );
  }

  void routeTest(String description, Future<void> Function(WidgetTester) run) {
    testWidgets(description, (tester) async {
      try {
        await run(tester);
      } finally {
        await tester.pump(const Duration(milliseconds: 800));
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
      }
    });
  }

  Future<void> tapValidity(WidgetTester tester) async {
    await open(tester, '/home');
    await container.read(validatedUserSessionProvider.future);
    await tester.tap(find.text('Open Validity'));
    await tester.pump();
  }

  routeTest('module tap starts search after both permissions pass', (
    tester,
  ) async {
    when(() => permission(BsResource.validity)).thenAnswer((_) async => true);
    when(
      () => permission(BsResource.validityBrowse),
    ).thenAnswer((_) async => true);
    await tapValidity(tester);
    await tester.pumpAndSettle();

    expect(find.text('Validity for $enterpriseCode'), findsOneWidget);
    verify(
      () => repository.search(params: params, criteria: criteria),
    ).called(1);
  });

  routeTest('module tap waits for browse permission before searching', (
    tester,
  ) async {
    final pending = Completer<bool>();
    when(() => permission(BsResource.validity)).thenAnswer((_) async => true);
    when(
      () => permission(BsResource.validityBrowse),
    ).thenAnswer((_) => pending.future);
    await tapValidity(tester);
    expect(container.read(tryAccessModuleControllerProvider).isLoading, isTrue);
    expect(find.text('Validity for $enterpriseCode'), findsNothing);
    verifyZeroInteractions(repository);

    pending.complete(true);
    await tester.pumpAndSettle();
    verify(
      () => repository.search(params: params, criteria: criteria),
    ).called(1);
  });

  for (final resource in [BsResource.validity, BsResource.validityBrowse]) {
    routeTest('module tap denies access when ${resource.name} is denied', (
      tester,
    ) async {
      when(
        () => permission(BsResource.validity),
      ).thenAnswer((_) async => resource != BsResource.validity);
      when(
        () => permission(BsResource.validityBrowse),
      ).thenAnswer((_) async => resource != BsResource.validityBrowse);
      await tapValidity(tester);
      await tester.pumpAndSettle();

      expect(find.text('User lacks permission'), findsOneWidget);
      verifyZeroInteractions(repository);
    });
  }

  routeTest('module tap reports a permission lookup failure', (tester) async {
    when(
      () => permission(BsResource.validity),
    ).thenAnswer((_) async => throw StateError('unavailable'));
    await tapValidity(tester);
    await tester.pumpAndSettle();

    expect(container.read(tryAccessModuleControllerProvider).hasError, isTrue);
    verifyZeroInteractions(repository);
  });

  for (final code in ['unknown', '0']) {
    routeTest(
      'direct URL rejects enterprise $code before checking permissions',
      (tester) async {
        await open(tester, '/home/$code/validity');
        await tester.pumpAndSettle();

        expect(find.byType(NotFoundPage), findsOneWidget);
        verifyZeroInteractions(permissions);
        verifyZeroInteractions(repository);
      },
    );
  }

  routeTest('direct URL leaves authorization to the API', (tester) async {
    when(
      () => repository.search(params: params, criteria: criteria),
    ).thenAnswer((_) async => throw HttpError.unauthorized);
    await open(tester, '/home/$enterpriseCode/validity');
    await tester.pumpAndSettle();
    verify(
      () => repository.search(params: params, criteria: criteria),
    ).called(1);

    expect(find.text('Validity for $enterpriseCode'), findsOneWidget);
    expect(
      container.read(validitySearchControllerProvider).error,
      HttpError.unauthorized,
    );
    verifyZeroInteractions(permissions);
  });
}
