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
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'\bdebi to\b'), 'debito')
        .replaceAll(RegExp(r'\b[vy]isa[ _]+electron\b'), 'visa electron');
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

    final card =
        method == ReceiptMethod.creditCard || method == ReceiptMethod.debitCard;
    final printedCopy = has(r'\bvia (?:do )?(?:cliente|estabeleci[mh]ento)\b');
    final cardSlip = card && printedCopy;
    final status = _status(text, cardSlip);
    const number = r'((?:\d{1,3}(?:\.\d{3})+|\d+)\s*[,.]\s*\d{2})(?!\d|[.,]\d)';
    const reais = r'\b(?:r\s*[$s]|brl)\s*';
    // A faded R$ can leave only S. Accept it only on a standalone
    // terminal amount line and still check for conflicting amounts.
    final amountSource = cardSlip
        ? raw.replaceAllMapped(
            RegExp(
              r'^[ \t]*[s$][ \t]*' + number + r'[ \t]*\r?$',
              multiLine: true,
              caseSensitive: false,
            ),
            (match) => 'BRL ${match[1]}',
          )
        : text;
    final amount =
        unique(
          r'\bvalor (?:pago|transferido|enviado|do pix|da transferencia|do pagamento)\s*:?\s*' +
              reais +
              number,
        ) ??
        unique(reais + number, amountSource);
    final cents = amount == null
        ? null
        : int.tryParse(amount.replaceAll(RegExp(r'\D'), ''));
    const cnpj =
        r'(\d{2}\s*\.?\s*\d{3}\s*\.?\s*\d{3}\s*/?\s*[\do]\d{3}\s*-?\s*\d{2})\b';
    final labelledRecipient = unique(
      r'(?:cnpj (?:do )?(?:recebedor|destinatario|favorecido)|(?:recebedor|destinatario|favorecido)\s*:?\s*(?:(?!pagador|origem|remetente|cnpj|cpf).){0,100}\bcnpj)\s*:?\s*' +
          cnpj,
    );
    final recipient =
        labelledRecipient ??
        (cardSlip && !has(r'\b(?:pagador|remetente|origem)\b')
            ? unique(r'\bcnpj\s*:?\s*' + cnpj)
            : null);
    final date = _paymentDate(text);
    return ReceiptReadingEntity(
      paymentType: method,
      cardBrand: card ? ReceiptCardBrand.detect(text) : null,
      acquirer: card ? ReceiptAcquirer.detect(raw) : null,
      documentType: !printedCopy && !has(r'comprovante')
          ? ReceiptDocument.unknown
          : card
          ? ReceiptDocument.terminalReceipt
          : ReceiptDocument.bankReceipt,
      transactionStatus: status,
      amountCents: cents != null && cents > 0 && cents <= 9007199254740991
          ? cents
          : null,
      currency: amount == null ? null : 'BRL',
      paymentDate: date.valid,
      invalidPaymentDate: date.invalid,
      hasPayerDetails: has(r'\b(?:pagador|remetente|quem pagou)\b'),
      recipientCnpj: recipient
          ?.replaceAll('o', '0')
          .replaceAll(RegExp(r'\D'), ''),
      installmentCount: card && has(r'\ba vista\b') && !has(r'\b\d+\s*x\b')
          ? 1
          : int.tryParse(unique(r'\b([1-9]\d?)\s*x\b') ?? ''),
      transactionReference: unique(
        r'(?:endtoend|id da transação|nsu)\s*:?\s*([a-z0-9-]{4,64})\b',
        raw,
      ),
    );
  }

  ReceiptStatus _status(String text, bool cardSlip) {
    bool has(String pattern) => RegExp(pattern).hasMatch(text);
    return switch (text) {
      _ when has(r'estorn|devolvid|revertid') => ReceiptStatus.reversed,
      _
          when has(
            r'cancelad|cancelamento|recusad|negad|declinad|nao (?:foi )?(?:autoriz|realiz|efetu|aprov|conclu|confirm|pag|envi|liquid|process)|falh',
          ) =>
        ReceiptStatus.cancelled,
      _ when has(r'agendad|agendamento|programad') => ReceiptStatus.scheduled,
      _ when has(r'pendente|processando|em processamento|aguardando') =>
        ReceiptStatus.pending,
      _ when cardSlip => ReceiptStatus.completed,
      _
          when has(
            r'\b(?:realizad|efetuad|concluid|aprovad|confirmad|liquidad)[ao]\b|\b(?:pix|transferencia|pagamento) (?:enviad|pag)[ao]\b|status\s*:?\s*pag[ao]\b|\b(?:pix|pagamento|transferencia) com sucesso\b',
          ) =>
        ReceiptStatus.completed,
      _ => ReceiptStatus.unknown,
    };
  }

  ({String? valid, String? invalid}) _paymentDate(String text) {
    // Terminal OCR can join the date to the clock or read a zero as O.
    final normalized = text.replaceAllMapped(
      RegExp(
        r'\b([\do]{1,2}\s*/\s*[\do]{1,2}\s*/\s*[\do]{4})'
        r'\s*(?=(?:[01]\d|2[0-3])\s*[h:]\s*[0-5]\d\b)',
      ),
      (match) => "${match[1]!.replaceAll('o', '0')} ",
    );
    const months = [
      'jan',
      'fev',
      'mar',
      'abr',
      'mai',
      'jun',
      'jul',
      'ago',
      'set',
      'out',
      'nov',
      'dez',
    ];
    const pattern =
        r'\b(?<day>\d{1,2})(?:'
        r'\s*(?<separator>[/.-])\s*(?<numericMonth>\d{1,2})\s*\k<separator>\s*'
        r'|(?:\s*[/.-]\s*| (?:de )?)'
        r'(?<namedMonth>jan(?:eiro)?|fev(?:ereiro)?|mar(?:co)?|abr(?:il)?|maio?|jun(?:ho)?|jul(?:ho)?|ago(?:sto)?|set(?:embro)?|out(?:ubro)?|nov(?:embro)?|dez(?:embro)?)'
        r'(?:\s*[/.-]\s*| (?:de )?))(?<year>\d{4})\b';
    final labelled = RegExp(
      r'\bdata (?:e hora )?(?:do pagamento|da transferencia|do pix|da transacao)\s*:?\s*' +
          pattern,
    ).allMatches(normalized);
    final matches = labelled.isEmpty
        ? RegExp(pattern).allMatches(normalized)
        : labelled;
    final dates = <String>{};
    final invalidDates = <String>{};
    for (final match in matches) {
      final numericMonth = match.namedGroup('numericMonth');
      final number = numericMonth != null
          ? int.parse(numericMonth)
          : months.indexOf(match.namedGroup('namedMonth')!.substring(0, 3)) + 1;
      final iso = [
        match.namedGroup('year')!,
        number.toString().padLeft(2, '0'),
        match.namedGroup('day')!.padLeft(2, '0'),
      ].join('-');
      if (DateTime.tryParse(iso)?.toIso8601String().startsWith(iso) == true) {
        dates.add(iso);
      } else {
        invalidDates.add(iso.split('-').reversed.join('/'));
      }
    }
    return (
      valid: dates.singleOrNull,
      invalid: dates.isEmpty ? invalidDates.singleOrNull : null,
    );
  }
}
