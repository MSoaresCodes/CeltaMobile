import 'dart:async';

import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/presentation/controllers/bs_version/bs_version.dart';
import 'package:celta_inventario/core/presentation/controllers/user_session/user_session.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/core/providers/enterprise/enterprise.dart';
import 'package:celta_inventario/core/providers/resource/resource.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/domain/repository/repository.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
import 'package:celta_inventario/features/validity/presentation/pages/components/components.dart';
import 'package:celta_inventario/features/validity/presentation/pages/pages.dart';
import 'package:celta_inventario/features/validity/providers.dart';
import 'package:celta_inventario/localization/localization.dart';
import 'package:celta_inventario/routing/routes/routes.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:celta_inventario/utils/utils.dart';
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
        bsVersionStateControllerProvider.overrideWithBuild(
          (_, _) => DateTime(2026, 12, 4),
        ),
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
                    module: Modules.validity,
                    pathParameters: {'enterpriseCode': '$enterpriseCode'},
                  ),
              child: const Text('Open Validity'),
            ),
          ),
          routes: [
            validityRoute([validityAddProductsRoute()]),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    ScreenUtil.I.configureScreen();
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

  Future<void> submitSearch(WidgetTester tester) async {
    final page = tester.widget<ValiditySearchPage>(
      find.byType(ValiditySearchPage),
    );
    expect(page.enterpriseCode, enterpriseCode);
    container
        .read(validitySearchControllerProvider(page.enterpriseCode).notifier)
        .search(criteria);
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  routeTest('batch entry keeps failed drafts and closes and reloads on save', (
    tester,
  ) async {
    when(
      () => permission(BsResource.validityInsert),
    ).thenAnswer((_) async => true);
    await open(tester, '/home/$enterpriseCode/validity');
    await tester.pumpAndSettle();
    await submitSearch(tester);

    await tester.tap(find.byTooltip('Add validity records'));
    await tester.pumpAndSettle();

    final page = tester.widget<ValidityAddProductsPage>(
      find.byType(ValidityAddProductsPage),
    );
    expect(page.enterpriseCode, enterpriseCode);
    final saveButton = find.ancestor(
      of: find.byIcon(Icons.save),
      matching: find.byType(IconButton),
    );
    await tapVisible(tester, saveButton);
    expect(find.byType(ValidityAddProductsPage), findsOneWidget);
    final provider = validityAddProductsDraftsControllerProvider(
      enterpriseCode,
    );
    final controller = container.read(provider.notifier);
    final today = brasiliaToday();
    final product = EntityFactory.makeProductEntity(
      productCode: 12,
      productPackingCode: 34,
    ).copyWith(PackingAbbreviation: 'BX');
    controller.addRow(
      product,
      ValidityRowDraft(null).copyWith(
        date: today,
        quantityText: '1,125',
        notes: 'First observation',
      ),
    );
    controller.addRow(
      product.copyWith(ProductPackingCode: 35),
      ValidityRowDraft(null).copyWith(date: today, quantityText: '2,125'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unsaved changes'));
    await tester.pumpAndSettle();
    expect(find.byType(ValidityProductTile), findsOneWidget);
    expect(find.textContaining('3,25'), findsOneWidget);
    await tester.tap(find.text('First observation'));
    await tester.pumpAndSettle();
    expect(find.byType(ValidityRowFields), findsNothing);
    await tapVisible(tester, find.text('Change'));
    expect(find.byType(ValidityRowFields), findsNWidgets(2));
    await tapVisible(tester, find.text('Delete all product records'));
    expect(container.read(provider).rows, hasLength(2));
    await tapVisible(tester, find.text('Cancel'));
    expect(find.byType(ValidityRowFields), findsNothing);

    final request = ValidityEntityFactory.makeInsertRequest(
      enterpriseCode: enterpriseCode,
      rows: [
        ValidityEntityFactory.makeInsert(
          productCode: 12,
          packingCode: 34,
          validityDate: today,
          quantity: 1.125,
          observations: 'First observation',
        ),
        ValidityEntityFactory.makeInsert(
          productCode: 12,
          packingCode: 35,
          validityDate: today,
          quantity: 2.125,
          observations: '',
        ),
      ],
    );
    when(
      () => repository.insertProduct(params: params, request: request),
    ).thenAnswer((_) async => throw HttpError.serverError);
    await tapVisible(tester, saveButton);
    expect(find.byType(ValidityAddProductsPage), findsOneWidget);
    expect(container.read(provider).rows, hasLength(2));
    expect(find.text('Error'), findsOneWidget);
    verify(
      () => repository.search(params: params, criteria: criteria),
    ).called(1);
    await tapVisible(tester, find.text('OK'));

    when(
      () => repository.insertProduct(params: params, request: request),
    ).thenAnswer((_) async => []);
    await tapVisible(tester, saveButton);
    expect(find.byType(ValidityAddProductsPage), findsNothing);
    expect(find.byType(ValiditySearchPage), findsOneWidget);
    verify(
      () => repository.insertProduct(params: params, request: request),
    ).called(2);
    verify(
      () => repository.search(params: params, criteria: criteria),
    ).called(1);
  });

  routeTest('batch entry action is hidden without insert permission', (
    tester,
  ) async {
    when(
      () => permission(BsResource.validityInsert),
    ).thenAnswer((_) async => false);
    await open(tester, '/home/$enterpriseCode/validity');
    await tester.pumpAndSettle();

    expect(find.byTooltip('Add validity records'), findsNothing);
  });

  routeTest('filters stay expanded until a search succeeds', (tester) async {
    final results = Completer<List<BSFValidityRecordEntity>>();
    when(
      () => repository.search(params: params, criteria: criteria),
    ).thenAnswer((_) => results.future);

    await open(tester, '/home/$enterpriseCode/validity');
    await tester.pumpAndSettle();
    final tile = find.descendant(
      of: find.byType(ValiditySearchFilters),
      matching: find.byType(ExpansionTile),
    );
    final controller = tester.widget<ExpansionTile>(tile).controller!;
    expect(controller.isExpanded, isTrue);

    container
        .read(validitySearchControllerProvider(enterpriseCode).notifier)
        .search(criteria);
    await tester.pump();
    expect(controller.isExpanded, isTrue);

    results.complete([]);
    await tester.pumpAndSettle();
    expect(controller.isExpanded, isFalse);
  });

  routeTest('module tap opens validity after both permissions pass', (
    tester,
  ) async {
    when(() => permission(BsResource.validity)).thenAnswer((_) async => true);
    when(
      () => permission(BsResource.validityBrowse),
    ).thenAnswer((_) async => true);
    await tapValidity(tester);
    await tester.pumpAndSettle();

    expect(find.byType(ValiditySearchPage), findsOneWidget);
    verifyZeroInteractions(repository);
    await submitSearch(tester);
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
    expect(find.byType(ValiditySearchPage), findsNothing);
    verifyZeroInteractions(repository);

    pending.complete(true);
    await tester.pumpAndSettle();
    await submitSearch(tester);
    verify(
      () => repository.search(params: params, criteria: criteria),
    ).called(1);
  });

  for (final resource in [BsResource.validity, BsResource.validityBrowse]) {
    routeTest('debug module tap can open when ${resource.name} is denied', (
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

      expect(find.byType(ValiditySearchPage), findsOneWidget);
      verify(() => permission(resource)).called(1);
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

  routeTest('change opens draft fields inside an expanded product', (
    tester,
  ) async {
    when(
      () => permission(BsResource.validityUpdate),
    ).thenAnswer((_) async => true);
    when(
      () => repository.search(params: params, criteria: criteria),
    ).thenAnswer(
      (_) async => [
        ValidityEntityFactory.makeRecord(enterpriseCode: enterpriseCode),
      ],
    );
    await open(tester, '/home/$enterpriseCode/validity');
    await tester.pumpAndSettle();
    await submitSearch(tester);

    final title = find.textContaining('Milk', findRichText: true);
    final tile = find.ancestor(of: title, matching: find.byType(ExpansionTile));
    await tester.ensureVisible(title);
    await tester.tap(title);
    await tester.pumpAndSettle();
    final change = find.descendant(of: tile, matching: find.text('Change'));
    await tester.ensureVisible(change);
    await tester.tap(change);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.descendant(of: tile, matching: find.byType(EditableText)),
      findsWidgets,
    );
  });

  final deletionRecords = [
    for (final code in [15, 16, 17])
      ValidityEntityFactory.makeRecord(
        enterpriseCode: enterpriseCode,
        code: code,
      ),
  ];
  final editorFields = find.descendant(
    of: find.byType(ExpansionTile),
    matching: find.byType(EditableText),
  );

  Future<void> openDeletionEditor(
    WidgetTester tester, {
    required bool canUpdate,
  }) async {
    when(
      () => permission(BsResource.validityUpdate),
    ).thenAnswer((_) async => canUpdate);
    when(
      () => permission(BsResource.validityInsert),
    ).thenAnswer((_) async => false);
    when(
      () => permission(BsResource.validityDelete),
    ).thenAnswer((_) async => true);
    when(
      () => repository.search(params: params, criteria: criteria),
    ).thenAnswer((_) async => [...deletionRecords]);

    await open(tester, '/home/$enterpriseCode/validity');
    await tester.pumpAndSettle();
    await submitSearch(tester);
    await tapVisible(tester, find.textContaining('Milk', findRichText: true));
    expect(find.byTooltip('Remove'), findsNothing);
    await tapVisible(tester, find.text('Change'));
    clearInteractions(repository);
  }

  routeTest('invalid quantity cannot save a previous valid draft value', (
    tester,
  ) async {
    await openDeletionEditor(tester, canUpdate: true);
    await tester.enterText(editorFields.first, '2,125');
    await tester.pump();
    await tester.enterText(editorFields.first, '2,1259');
    await tester.pump();
    await tapVisible(tester, find.text('Save'));

    final record = deletionRecords.first;
    final drafts = container.read(
      validityDraftsControllerProvider(
        enterpriseCode,
        record.productCode,
        record.productPackingCode,
      ),
    );
    expect(drafts!.rows.first.quantity, isNull);
    verifyZeroInteractions(repository);
  });

  routeTest('removing a middle draft keeps text in the adjacent row', (
    tester,
  ) async {
    await openDeletionEditor(tester, canUpdate: true);
    await tester.ensureVisible(editorFields.last);
    await tester.enterText(editorFields.last, 'Third row');
    await tester.pump();

    await tapVisible(tester, find.byTooltip('Remove').at(1));

    expect(find.byTooltip('Remove'), findsNWidgets(2));
    expect(
      tester.widget<EditableText>(editorFields.last).controller.text,
      'Third row',
    );
    verifyZeroInteractions(repository);
  });

  routeTest('delete-only users can cancel a staged bulk removal', (
    tester,
  ) async {
    await openDeletionEditor(tester, canUpdate: false);
    expect(editorFields, findsNothing);
    await tapVisible(tester, find.text('Delete all product records'));
    expect(find.byTooltip('Remove'), findsNothing);
    await tapVisible(tester, find.text('Cancel'));

    expect(find.text('Change'), findsOneWidget);
    expect(find.text('Counted'), findsWidgets);
    verifyZeroInteractions(repository);
  });

  routeTest('saving an empty editor sends one batch for all removed records', (
    tester,
  ) async {
    await openDeletionEditor(tester, canUpdate: false);
    final first = deletionRecords.first;
    final batch = BSFValidityBatchSaveRequestEntity(
      enterpriseCode: first.enterpriseCode,
      productCode: first.productCode,
      productPackingCode: first.productPackingCode,
      deletedCodes: deletionRecords.map((record) => record.code).toList(),
    );
    when(
      () => repository.saveBatch(params: params, request: batch),
    ).thenAnswer((_) async {});
    when(
      () => repository.search(params: params, criteria: criteria),
    ).thenAnswer((_) async => []);

    await tapVisible(tester, find.text('Delete all product records'));
    verifyZeroInteractions(repository);
    await tapVisible(tester, find.text('Save'));

    verify(
      () => repository.saveBatch(params: params, request: batch),
    ).called(1);
    expect(find.textContaining('Milk', findRichText: true), findsNothing);
  });

  routeTest('direct URL leaves authorization to the API', (tester) async {
    when(
      () => repository.search(params: params, criteria: criteria),
    ).thenAnswer((_) async => throw HttpError.unauthorized);
    await open(tester, '/home/$enterpriseCode/validity');
    await tester.pumpAndSettle();
    expect(find.byType(ValiditySearchPage), findsOneWidget);
    verifyZeroInteractions(repository);
    await submitSearch(tester);
    verify(
      () => repository.search(params: params, criteria: criteria),
    ).called(1);

    expect(
      container.read(validitySearchControllerProvider(enterpriseCode)).error,
      HttpError.unauthorized,
    );
    verifyNever(() => permission(BsResource.validity));
    verifyNever(() => permission(BsResource.validityBrowse));
  });
}
