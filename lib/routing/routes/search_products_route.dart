import 'package:celta_inventario/features/search_products/presentation/pages/pages.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:go_router/go_router.dart';

RouteBase searchProductsRoute() => GoRoute(
  path: ':enterpriseCode/search-products',
  name: Routes.searchProducts.name,
  builder: (context, state) {
    return SearchProductsPage(
      enterpriseCode: int.parse(
        state.pathParameters['enterpriseCode'].toString(),
      ),
    );
  },
);
