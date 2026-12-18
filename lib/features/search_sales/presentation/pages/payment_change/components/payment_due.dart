import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/payment_change/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class PaymentDue extends StatelessWidget {
  final PaymentChangeDraftState state;
  const PaymentDue(this.state, {super.key});

  @override
  Widget build(BuildContext context) => PaymentMoney(
    state.activeDueCents == null
        ? context.l10n.paymentLastConfirmedDue
        : context.l10n.paymentNetDue,
    state.activeGroup!.dueCents,
  );
}
