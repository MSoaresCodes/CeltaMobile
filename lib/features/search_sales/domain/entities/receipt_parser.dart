import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class ReceiptParser {
  const ReceiptParser();

  ReceiptReadingEntity parse(String raw) {
    final text = raw
        .toLowerCase()
        .replaceAll(RegExp('[áàãâ]'), 'a')
        .replaceAll(RegExp('[éê]'), 'e')
        .replaceAll('í', 'i')
        .replaceAll(RegExp('[óôõ]'), 'o')
        .replaceAll('ç', 'c');
    bool has(String pattern) => RegExp(pattern).hasMatch(text);
    String? unique(String pattern, [String? source]) => RegExp(
      pattern,
      caseSensitive: false,
    ).allMatches(source ?? text).map((m) => m[1]!).toSet().singleOrNull;

    final method =
        [
          if (has(r'\bpix\b')) ReceiptMethod.pix,
          if (has(r'\bdebito\b')) ReceiptMethod.debitCard,
          if (has(r'\bcredito\b')) ReceiptMethod.creditCard,
          if (has(r'\bted\b') ||
              (!has(r'\bpix\b') && has(r'transferencia bancaria')))
            ReceiptMethod.bankTransfer,
        ].singleOrNull ??
        ReceiptMethod.unknown;

    final status = switch (text) {
      _ when has(r'estorn|devolvid|revertid') => ReceiptStatus.reversed,
      _
          when has(
            r'cancelad|recusad|negad|nao (?:foi )?(?:realiz|efetu|aprov|conclu)|falh',
          ) =>
        ReceiptStatus.cancelled,
      _ when has(r'agendad|agendamento|programad') => ReceiptStatus.scheduled,
      _ when has(r'pendente|processando|em processamento|aguardando') =>
        ReceiptStatus.pending,
      _ when has(r'\b(?:realizad|efetuad|concluid|aprovad|confirmad)[ao]\b') =>
        ReceiptStatus.completed,
      _ => ReceiptStatus.unknown,
    };
    final amount = unique(
      r'r\$\s*((?:[0-9]{1,3}(?:\.[0-9]{3})+|[0-9]+),[0-9]{2})(?![0-9])',
    );
    final cents = amount == null
        ? null
        : int.tryParse(amount.replaceAll(RegExp('[.,]'), ''));
    final date = unique(r'\b(\d{2}/\d{2}/\d{4})\b');
    final recipient = unique(
      r'cnpj (?:do )?(?:recebedor|destinatario|favorecido)\s*:?\s*(\d{2}\.?\d{3}\.?\d{3}/?\d{4}-?\d{2})\b',
    );
    final card =
        method == ReceiptMethod.creditCard || method == ReceiptMethod.debitCard;
    return ReceiptReadingEntity(
      paymentType: method,
      documentType: !has(r'comprovante|via (?:do )?(?:cliente|estabelecimento)')
          ? ReceiptDocument.unknown
          : card
          ? ReceiptDocument.terminalReceipt
          : ReceiptDocument.bankReceipt,
      transactionStatus: status,
      amountCents: cents != null && cents > 0 && cents <= 9007199254740991
          ? cents
          : null,
      currency: amount == null ? null : 'BRL',
      paymentDate: _date(date),
      recipientCnpj: recipient?.replaceAll(RegExp(r'\D'), ''),
      installmentCount: int.tryParse(unique(r'\b([1-9]\d?)\s*x\b') ?? ''),
      transactionReference: unique(
        r'(?:endtoend|id da transação|nsu)\s*:?\s*([a-z0-9-]{4,64})\b',
        raw,
      ),
    );
  }

  String? _date(String? value) {
    if (value == null) return null;
    final parts = value.split('/').reversed.join('-');
    final parsed = DateTime.tryParse(parts);
    return parsed?.toIso8601String().startsWith(parts) == true ? parts : null;
  }
}
