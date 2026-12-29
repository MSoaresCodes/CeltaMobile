import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class ReceiptParser {
  const ReceiptParser();

  // Only repair gaps in known labels. Joining unrelated words could turn
  // "a vista" into a brand or merge adjacent identifiers.
  static String _spaced(String word) => word.split('').join(' ?');
  static final _copy = RegExp(
    r'\bv ?i ?a ?(?:d ?o ?)?(?:'
    '${_spaced("cliente")}|${_spaced("estabelecimento").replaceFirst("m", "[mh]")}'
    r')\b',
  );
  static final _debit = RegExp(r'\b' + _spaced('debit') + r' ?[o0]\b');
  static final _credit = RegExp(r'\b' + _spaced('credit') + r' ?[o0]\b');
  static final _cnpjLabel = RegExp(r'\bc ?n ?p ?j(?=\b|\d)');

  ReceiptReadingEntity parse(String raw) {
    final text = raw
        .toLowerCase()
        .replaceAll(RegExp('[áàãâ]'), 'a')
        .replaceAll(RegExp('[éê]'), 'e')
        .replaceAll('í', 'i')
        .replaceAll(RegExp('[óôõ]'), 'o')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(_cnpjLabel, 'cnpj')
        .replaceAll(RegExp(r'\b[vy]isa[ _]+electron\b'), 'visa electron');
    bool has(String pattern) => RegExp(pattern).hasMatch(text);
    String? unique(String pattern, [String? source]) => RegExp(
      pattern,
      caseSensitive: false,
    ).allMatches(source ?? text).map((m) => m[1]!).toSet().singleOrNull;

    final method =
        [
          if (has(r'\bpix\b')) ReceiptMethod.pix,
          if (_debit.hasMatch(text)) ReceiptMethod.debitCard,
          if (_credit.hasMatch(text)) ReceiptMethod.creditCard,
          if (has(r'\bted\b') ||
              (!has(r'\bpix\b') && has(r'transferencia bancaria')))
            ReceiptMethod.bankTransfer,
        ].singleOrNull ??
        ReceiptMethod.unknown;

    final card =
        method == ReceiptMethod.creditCard || method == ReceiptMethod.debitCard;
    final printedCopy = _copy.hasMatch(text);
    // A cropped header needs independent evidence of a terminal sale.
    final cardSlip =
        card &&
        (printedCopy ||
            _terminalSale.hasMatch(text) &&
                _approval.hasMatch(text) &&
                _terminalId.hasMatch(text));
    final status = _status(text, cardSlip);
    final recipient = _recipient(text, cardSlip);
    final cents = _amountCents(text, raw, cardSlip, recipient);
    final date = _paymentDate(text);
    return ReceiptReadingEntity(
      paymentType: method,
      cardBrand: card ? ReceiptCardBrand.detect(text) : null,
      acquirer: card ? ReceiptAcquirer.detect(raw) : null,
      documentType: !cardSlip && !printedCopy && !has(r'comprovante')
          ? ReceiptDocument.unknown
          : card
          ? ReceiptDocument.terminalReceipt
          : ReceiptDocument.bankReceipt,
      transactionStatus: status,
      amountCents: cents,
      currency: cents == null ? null : 'BRL',
      paymentDate: date.valid,
      invalidPaymentDate: date.invalid,
      hasPayerDetails: has(r'\b(?:pagador|remetente|quem pagou)\b'),
      recipientCnpj: recipient,
      installmentCount: _installmentCount(text, card),
      transactionReference: unique(
        r'(?:endtoend|id da transação|nsu)\s*:?\s*([a-z0-9-]{4,64})\b',
        raw,
      ),
    );
  }

  static final _installments = RegExp(
    r'\b(\d+)\s*(?:x|vezes|parcelas?(?!\s*[:=-]))\b'
    r'|\bparcelas?\s*[:=-]\s*(\d+)\b',
  );

  int? _installmentCount(String text, bool card) {
    final counts = _installments
        .allMatches(text)
        .map((match) => int.tryParse(match[1] ?? match[2]!))
        .toSet();
    // Default only when there is no count. Conflicting counts need review.
    if (counts.isEmpty) return card ? 1 : null;
    final count = counts.singleOrNull;
    return count != null && count > 0 && count <= 99 ? count : null;
  }

  static final _terminalSale = RegExp(r'\bvenda\b');
  static final _approval = RegExp(r'\b(?:autorizad|aprovad)[ao]\b');
  static final _terminalId = RegExp(r'\b(?:nsu|auto)\s*:?\s*\d{4,16}\b');
  static const _number =
      r'((?:\d{1,3}(?:[ \t]*\.[ \t]*\d{3})+|\d+)\s*[,.]\s*\d{2})(?!\w|[.,]\d)';
  static const _reais = r'\b(?:r\s*[$s]|brl)\s*' + _number;
  static final _money = RegExp(_reais);
  static final _bankPayment = RegExp(
    r'\bvalor (?:pago|transferido|enviado|do pix|da transferencia|do pagamento)\s*:?\s*' +
        _reais,
  );
  // A lone R, S or $ is only meaningful on a terminal amount line.
  static RegExp _terminalMoney(String prefix) => RegExp(
    r'^[ \t]*(?:(?:valor(?: total)?|total)[ \t]*:?[ \t]*)?' +
        prefix +
        r'[ \t]*(?:\r?\n[ \t]*)?' +
        _number +
        r'[ \t]*\r?$',
    multiLine: true,
    caseSensitive: false,
  );
  static final _fadedMoney = _terminalMoney(r'[rs$]');
  // OCR can read R$ as Bs. Require a merchant CNPJ for this ambiguous prefix.
  static final _merchantMoney = _terminalMoney(r'(?:[rs$]|b[ \t]*[s$])');
  static final _nonDigit = RegExp(r'\D');

  int? _amountCents(String text, String raw, bool cardSlip, String? recipient) {
    final terminal = recipient == null ? _fadedMoney : _merchantMoney;
    final labelled = cardSlip
        ? const <RegExpMatch>[]
        : _bankPayment.allMatches(text);
    final candidates = [
      if (labelled.isNotEmpty) ...labelled else ..._money.allMatches(text),
      if (cardSlip) ...terminal.allMatches(raw.replaceAll('\u00a0', ' ')),
    ];
    // Compare cents so repeated totals with different punctuation agree.
    final cents = candidates
        .map((match) => int.tryParse(match[1]!.replaceAll(_nonDigit, '')))
        .toSet()
        .singleOrNull;
    return cents != null && cents > 0 && cents <= 9007199254740991
        ? cents
        : null;
  }

  static const _cnpj =
      r'(\d{2}\s*\.?\s*\d{3}\s*\.?\s*\d{3}\s*/?\s*[\do]\d{3}\s*-?\s*\d{2})\b';
  static final _labelledRecipient = RegExp(
    r'(?:cnpj (?:do )?(?:recebedor|destinatario|favorecido)|(?:recebedor|destinatario|favorecido)\s*:?\s*(?:(?!pagador|origem|remetente|quem pagou|cnpj|cpf).){0,100}\bcnpj)\s*:?\s*' +
        _cnpj,
  );
  static final _merchant = RegExp(r'\bcnpj\s*:?\s*' + _cnpj);

  String? _recipient(String text, bool cardSlip) {
    var matches = _labelledRecipient.allMatches(text);
    if (matches.isEmpty &&
        cardSlip &&
        !RegExp(
          r'\b(?:pagador|remetente|origem|quem pagou)\b',
        ).hasMatch(text)) {
      matches = _merchant.allMatches(text);
    }
    return matches
        .map((m) => m[1]!.replaceAll('o', '0').replaceAll(_nonDigit, ''))
        .toSet()
        .singleOrNull;
  }

  ReceiptStatus _status(String text, bool cardSlip) {
    bool has(String pattern) => RegExp(pattern).hasMatch(text);
    // Use compact OCR spelling only to veto completion, never to infer it.
    final compact = text.replaceAll(RegExp(r'[ :_-]'), '').replaceAll('0', 'o');
    bool blocked(String pattern) => RegExp(pattern).hasMatch(compact);
    return switch (text) {
      _ when blocked(r'estorn|devolvid|revertid') => ReceiptStatus.reversed,
      _
          when blocked(
            r'cancelad|cancelamento|recusad|negad|declinad|nao(?:foi)?(?:autoriz|realiz|efetu|aprov|conclu|confirm|pag|envi|liquid|process|aceit|permitid)|falh',
          ) =>
        ReceiptStatus.cancelled,
      _ when blocked(r'agendad|agendamento|programad') =>
        ReceiptStatus.scheduled,
      _ when blocked(r'pendente|processando|emprocessamento|aguardando') =>
        ReceiptStatus.pending,
      _ when blocked('preautoriz') => ReceiptStatus.unknown,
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
