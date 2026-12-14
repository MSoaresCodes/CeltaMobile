import 'package:celta_inventario/features/search_sales/presentation/pages/pages.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:go_router/go_router.dart';

RouteBase searchSalesRoute(List<RouteBase> routes) => GoRoute(
  path: ':enterpriseCode/search-sales',
  name: Routes.searchSales.name,
  routes: routes,
  builder: (context, state) => DailySalesPage(
    enterpriseCode: int.parse(state.pathParameters['enterpriseCode']!),
  ),
);
