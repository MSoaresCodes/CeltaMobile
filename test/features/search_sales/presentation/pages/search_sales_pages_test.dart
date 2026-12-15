import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/enterprises/enterprises.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/pages.dart';
import 'package:celta_inventario/localization/localization.dart';
import 'package:celta_inventario/routing/routes/routes.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class EmptyEnterprisesController extends EnterprisesStateController {
  @override
  Future<List<EnterpriseEntity>> build({int? enterpriseCode}) async => [];
}

void main() {
  testWidgets(
    'selecting one billing day reloads the list and shows its empty state',
    (tester) async {
      ScreenUtil.I.configureScreen();
      final today = DateUtils.dateOnly(DateTime.now());
      final previousDay = DateTime(today.year, today.month, today.day - 1);
      final requests = <SaleMovementQuery>[];
      final emptyPage = SaleMovementModel.fromJson(const {
        'totalRecords': 0,
        'recordsByPage': 100,
        'recordsOnThisPage': 0,
        'totalPages': 0,
        'actualPage': 1,
        'collection': [],
      }).toEntity();
      final router = GoRouter(
        initialLocation: '/42/search-sales',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Scaffold(),
            routes: [searchSalesRoute([])],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            enterprisesStateControllerProvider().overrideWith(
              EmptyEnterprisesController.new,
            ),
            dailySalesProvider.overrideWith((ref, query) {
              requests.add(query);
              return emptyPage;
            }),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(requests, [
        SaleMovementQuery.daily(enterpriseId: 42, billingDay: today),
      ]);

      await tester.tap(
        find.byWidgetPredicate((widget) => widget is OutlinedButton),
      );
      await tester.pumpAndSettle();
      final calendar = find.byType(CalendarDatePicker);
      tester.widget<CalendarDatePicker>(calendar).onDateChanged(previousDay);
      final labels = MaterialLocalizations.of(tester.element(calendar));
      await tester.tap(find.text(labels.okButtonLabel));
      await tester.pumpAndSettle();

      expect(requests, [
        SaleMovementQuery.daily(enterpriseId: 42, billingDay: today),
        SaleMovementQuery.daily(enterpriseId: 42, billingDay: previousDay),
      ]);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(DailySalesPage)),
      );
      expect(find.text(l10n.noSalesFound), findsOneWidget);
    },
  );

  final query = SaleMovementQuery.details(
    enterpriseId: 42,
    billingDay: DateTime(2026, 12, 31),
    documentNumber: '00123',
  );
  const productName =
      'A long product name with packing information for a narrow screen';
  final sale = SaleMovementItemModel.fromJson(const {
    'documentNumber': '00123',
    'dateHourOfBilling': '2026-12-31T23:59:59.997',
    'products': [
      {
        'product': {'name': productName},
      },
    ],
    'paymentFinalizations': [
      {
        'finalization': {'name': 'Test cash payment'},
        'value': 12,
      },
      {
        'finalization': {'name': 'Test card payment'},
        'value': 24,
      },
    ],
  }).toEntity();

  for (final size in [const Size(360, 640), const Size(1280, 800)]) {
    testWidgets(
      'details displays long products and split payments at ${size.width}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        ScreenUtil.I.configureScreen();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              enterprisesStateControllerProvider().overrideWith(
                EmptyEnterprisesController.new,
              ),
              saleMovementDetailsProvider(query).overrideWith((ref) => sale),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SaleMovementDetailsPage(query: query),
            ),
          ),
        );
        await tester.pumpAndSettle();
        Finder subtitle(String value) => find.byWidgetPredicate(
          (widget) => widget is TitleAndSubTitle && widget.subTitle == value,
        );
        expect(subtitle('00123'), findsOneWidget);
        expect(subtitle('31/12/2026 23:59'), findsOneWidget);
        await tester.scrollUntilVisible(subtitle(productName), 100);
        await tester.scrollUntilVisible(subtitle('Test cash payment'), 100);
        await tester.scrollUntilVisible(subtitle('Test card payment'), 100);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
