import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../domain/entities/payment_change/payment_change_entity_factory.dart';

void main() {
  final fiscal = PaymentChangeEntityFactory.makeGroup();
  final other = PaymentChangeEntityFactory.makeGroup(
    representation: PaymentChangeRepresentation.nonFiscal,
  );
  final draft = PaymentChangeEntityFactory.makeDraft(groups: [fiscal, other]);

  test('withGroup changes navigation without mutating the draft', () {
    final initial = PaymentChangeDraftState(draft: draft);
    final active = initial.withGroup(.second);
    expect(initial.activeGroup, isNull);
    expect(active.activeGroup, same(other));
    expect(active.draft, same(draft));
    expect(active.withGroup(null), initial);
  });

  test('activeDueCents hides only outdated amounts and snapshots the set', () {
    final stale = {fiscal.representation};
    final state = PaymentChangeDraftState(
      draft: draft,
      groupsNeedingRecalculation: stale,
    );
    stale.clear();
    expect(state.groupsNeedingRecalculation.clear, throwsUnsupportedError);
    expect(state.withGroup(.first).activeDueCents, isNull);
    expect(state.withGroup(.second).activeDueCents, other.dueCents);
  });

  test(
    'editing and changing steps retain the initial draft for comparison',
    () {
      final initial = PaymentChangeDraftState(draft: draft);
      final proposed = PaymentChangeEntityFactory.makeDraft(
        groups: [fiscal, other],
        surcharge: PaymentChangeEntityFactory.makeAdjustment(value: 100),
      );
      final edited = initial
          .withDraft(
            proposed,
            groupsNeedingRecalculation: {other.representation},
          )
          .withGroup(.second);

      expect(initial.hasDraftChanges, isFalse);
      expect(edited.initialDraft, same(draft));
      expect(edited.hasDraftChanges, isTrue);
      expect(edited.groupsNeedingRecalculation, {other.representation});
      expect(edited.withDraft(draft).hasDraftChanges, isFalse);
    },
  );
}
