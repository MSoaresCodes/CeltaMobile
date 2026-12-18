import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:flutter/material.dart';

class PaymentDateButton extends StatelessWidget {
  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  const PaymentDateButton({
    super.key,
    required this.label,
    required this.date,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => PrimaryTextButton(
    text: '$label  ${MaterialLocalizations.of(context).formatShortDate(date)}',
    onPressed: () async {
      final picked = await GetNewDate.get(
        context: context,
        currentSelectedDate: DateTime(date.year, date.month, date.day),
        minimumDate: DateTime(1),
        maximumDate: DateTime(9999, 12, 31),
        insertHoursAndMinutes: false,
      );
      if (context.mounted && picked != null) onChanged(picked);
    },
  );
}
