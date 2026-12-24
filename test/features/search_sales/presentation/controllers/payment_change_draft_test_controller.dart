import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';

class PaymentChangeDraftTestController extends PaymentChangeDraftController {
  void seedProposal(List<PaymentChangeGroupEntity> groups) {
    final current = state!;
    state = current.withDraft(
      PaymentChangeDraftEntity(
        discount: current.draft.discount,
        surcharge: current.draft.surcharge,
        groups: groups,
      ),
      generatedGroups: groups.map((g) => g.representation).toSet(),
    );
  }
}
