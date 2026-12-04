import 'package:celta_inventario/features/validity/presentation/pages/pages.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:go_router/go_router.dart';

RouteBase validityRoute() => GoRoute(
  path: ':enterpriseCode/validity',
  name: Routes.validity.name,
  builder: (context, state) {
    final code = int.parse(state.pathParameters['enterpriseCode']!);
    return ValiditySearchPage(enterpriseCode: code);
  },
);
