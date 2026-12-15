import 'dart:async';

import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/components/components.dart';
import 'package:celta_inventario/localization/localization.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

SaleMovementEntity makePage(int page) => SaleMovementModel.fromJson({
  'totalRecords': 2,
  'recordsByPage': 1,
  'recordsOnThisPage': 1,
  'totalPages': 2,
  'actualPage': page,
  'collection': [
    {
      'id': page,
      'documentNumber': '00$page',
      'dateHourOfBilling': '2026-12-14T23:59:59.997',
    },
  ],
}).toEntity();

void main() {
  testWidgets('vertical scrolling loads and appends the next page once', (
    tester,
  ) async {
    final day = DateTime(2026, 12, 14);
    final query = SaleMovementQuery.daily(enterpriseId: 42, billingDay: day);
    final next = SaleMovementQuery.daily(
      enterpriseId: 42,
      billingDay: day,
      page: 2,
    );
    final response = Completer<SaleMovementEntity>();
    var requests = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dailySalesProvider(query).overrideWith((ref) => makePage(1)),
          dailySalesProvider(next).overrideWith((ref) {
            requests++;
            return response.future;
          }),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: DailySalesScrollableResults(query: query)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final table = find.byType(DailySalesTable);
    void scrollNearEnd([AxisDirection direction = AxisDirection.down]) {
      final context = tester.element(table);
      ScrollUpdateNotification(
        context: context,
        scrollDelta: 20,
        metrics: FixedScrollMetrics(
          minScrollExtent: 0,
          maxScrollExtent: 200,
          pixels: 190,
          viewportDimension: 400,
          axisDirection: direction,
          devicePixelRatio: 1,
        ),
      ).dispatch(context);
    }

    scrollNearEnd(AxisDirection.right);
    await tester.pumpAndSettle();
    expect(requests, 0);

    scrollNearEnd();
    scrollNearEnd();
    await tester.pump();
    await tester.pump();
    expect(requests, 1);
    expect(tester.widget<DailySalesTable>(table).items.single.id, 1);

    response.complete(makePage(2));
    await tester.pumpAndSettle();
    expect(tester.widget<DailySalesTable>(table).items.map((sale) => sale.id), [
      1,
      2,
    ]);

    scrollNearEnd();
    await tester.pumpAndSettle();
    expect(requests, 1);
  });

  testWidgets('row tap passes the sales lookup and back preserves the list', (
    tester,
  ) async {
    const enterprise = '42';
    final query = SaleMovementQuery.daily(
      enterpriseId: 42,
      billingDay: DateTime(2026, 12, 14),
    );
    var listRequests = 0;
    final router = GoRouter(
      initialLocation: '/$enterprise/search-sales',
      routes: [
        GoRoute(
          path: '/:enterpriseCode/search-sales',
          builder: (context, state) =>
              Scaffold(body: DailySalesScrollableResults(query: query)),
          routes: [
            GoRoute(
              path: 'details',
              name: Routes.searchSalesDetails.name,
              builder: (context, state) => const Scaffold(),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dailySalesProvider(query).overrideWith((ref) {
            listRequests++;
            return makePage(1);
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

    await tester.tap(find.text('001'));
    await tester.pumpAndSettle();
    final state = router.routerDelegate.currentConfiguration.last;
    final uri = state is ImperativeRouteMatch
        ? state.matches.uri
        : router.routerDelegate.currentConfiguration.uri;
    expect(uri.path, '/$enterprise/search-sales/details');
    expect(uri.queryParameters, {
      'day': '2026-12-14T00:00:00.000',
      'document': '001',
    });

    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('001'), findsOneWidget);
    expect(listRequests, 1);
  });
}
