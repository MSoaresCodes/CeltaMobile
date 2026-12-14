import 'package:celta_inventario/core/domain/entities/entities.dart';

enum HomeModuleGroup {
  stock([
    .adjustStock,
    .inventory,
    .stockReplacement,
    .transferBetweenStocks,
    .validity,
  ]),
  adjustments([.adjustCost, .adjustPrice, .printLabel]),
  orders([.buyRequest, .transferRequest, .saleRequest]),
  purchases([.buyMovement, .buyQuotation]),
  operations([
    .processAuthorization,
    .expeditionConference,
    .receipt,
    .customerRegister,
    .synchronizer,
  ]),
  inquiries([.searchProducts, .searchSales, .competingPrices, .reports]);

  const HomeModuleGroup(this.modules);

  final List<Modules> modules;
}
