import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PaymentChangeScope extends StatelessWidget {
  final PaymentChangeArgs args;
  final Widget child;

  const PaymentChangeScope({
    super.key,
    required this.args,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => ProviderScope(
    key: ValueKey(args),
    overrides: [paymentChangeArgsProvider.overrideWithValue(args)],
    child: child,
  );
}
