import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'daily_sales_query_controller.g.dart';

@riverpod
class DailySalesQueryController extends _$DailySalesQueryController {
  @override
  SaleMovementQuery? build(int enterpriseCode) => null;

  void search({
    required DateTime billingDay,
    required bool cancelled,
    required String couponNumber,
  }) {
    final documentNumber = couponNumber.trim();
    final query = SaleMovementQuery.daily(
      enterpriseId: enterpriseCode,
      billingDay: billingDay,
      cancelled: cancelled,
      documentNumber: documentNumber.isEmpty ? null : documentNumber,
    );
    ref.invalidate(dailySalesProvider(query));
    state = query;
  }
}
