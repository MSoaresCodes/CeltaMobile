import 'dart:io';

import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ReceiptImagePreview extends StatelessWidget {
  const ReceiptImagePreview(this.path, {super.key});
  final String path;

  @override
  Widget build(BuildContext context) => InteractiveViewer(
    child: Center(
      child: Image.file(
        File(path),
        fit: BoxFit.contain,
        semanticLabel: context.l10n.receiptPreview,
        errorBuilder: (_, _, _) => Text(context.l10n.receiptInvalidImage),
      ),
    ),
  );
}
