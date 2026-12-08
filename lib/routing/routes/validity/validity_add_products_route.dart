import 'package:celta_inventario/features/validity/presentation/pages/pages.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:go_router/go_router.dart';

RouteBase validityAddProductsRoute() => GoRoute(
  path: 'validity-add-products',
  name: Routes.validityAddProducts.name,
  builder: (context, state) => ValidityAddProductsPage(
    enterpriseCode: int.parse(state.pathParameters['enterpriseCode']!),
  ),
);
