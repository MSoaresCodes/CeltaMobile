import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class PaymentMoney extends StatelessWidget {
  final String label;
  final int? cents;
  const PaymentMoney(this.label, this.cents, {super.key});

  @override
  Widget build(BuildContext context) => TitleAndSubTitle(
    title: label,
    subTitle: cents == null ? context.l10n.paymentRecalculate : cents! / 100,
    subTitleIsPrice: cents != null,
  );
}
