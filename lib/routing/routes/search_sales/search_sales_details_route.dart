import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/pages.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:go_router/go_router.dart';

RouteBase searchSalesDetailsRoute() => GoRoute(
  path: 'details',
  name: Routes.searchSalesDetails.name,
  builder: (context, state) {
    final enterprise = int.tryParse(
      state.pathParameters['enterpriseCode'] ?? '',
    );
    final day = DateTime.tryParse(state.uri.queryParameters['day'] ?? '');
    final document = state.uri.queryParameters['document'];
    return SaleMovementDetailsPage(
      query: enterprise == null || day == null || document == null
          ? null
          : SaleMovementQuery.details(
              enterpriseId: enterprise,
              billingDay: day,
              documentNumber: document,
            ),
    );
  },
);
