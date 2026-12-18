import 'package:celta_inventario/features/search_sales/presentation/pages/pages.dart';
import 'package:celta_inventario/routing/routes/search_sales/search_sales.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:go_router/go_router.dart';

RouteBase searchSalesPaymentChangeRoute() => GoRoute(
  path: 'change-payments',
  name: Routes.searchSalesPaymentChange.name,
  builder: (context, state) =>
      PaymentChangePage(query: saleDetailsQuery(state)),
);
