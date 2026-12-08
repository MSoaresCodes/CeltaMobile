import 'package:celta_inventario/features/validity/presentation/pages/pages.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:go_router/go_router.dart';

RouteBase validityRoute(List<RouteBase> routes) => GoRoute(
  path: ':enterpriseCode/validity',
  name: Routes.validity.name,
  routes: routes,
  builder: (context, state) {
    final code = int.parse(state.pathParameters['enterpriseCode']!);
    return ValiditySearchPage(enterpriseCode: code);
  },
);
