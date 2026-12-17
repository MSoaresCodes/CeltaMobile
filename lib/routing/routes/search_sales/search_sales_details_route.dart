import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/pages.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:go_router/go_router.dart';

RouteBase searchSalesDetailsRoute() => GoRoute(
  path: 'details/:movementId',
  name: Routes.searchSalesDetails.name,
  builder: (context, state) {
    final enterprise = int.tryParse(
      state.pathParameters['enterpriseCode'] ?? '',
    );
    final movementId = int.tryParse(state.pathParameters['movementId'] ?? '');
    final day = DateTime.tryParse(state.uri.queryParameters['day'] ?? '');
    final document = state.uri.queryParameters['document'];
    return SaleMovementDetailsPage(
      query:
          enterprise == null ||
              day == null ||
              document == null ||
              (movementId == null || movementId <= 0)
          ? null
          : SaleMovementQuery.details(
              enterpriseId: enterprise,
              movementId: movementId,
              billingDay: day,
              documentNumber: document,
            ),
    );
  },
);
