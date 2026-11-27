import 'package:celta_inventario/core/domain/entities/entities.dart';

enum HomeModuleGroup {
  stock([
    Modules.adjustStock,
    Modules.inventory,
    Modules.stockReplacement,
    Modules.transferBetweenStocks,
  ]),
  adjustments([Modules.adjustCost, Modules.adjustPrice, Modules.printLabel]),
  orders([Modules.buyRequest, Modules.transferRequest, Modules.saleRequest]),
  purchases([Modules.buyMovement, Modules.buyQuotation]),
  operations([
    Modules.processAuthorization,
    Modules.expeditionConference,
    Modules.receipt,
    Modules.customerRegister,
    Modules.synchronizer,
  ]),
  inquiries([Modules.searchProducts, Modules.competingPrices, Modules.reports]);

  const HomeModuleGroup(this.modules);

  final List<Modules> modules;
}
