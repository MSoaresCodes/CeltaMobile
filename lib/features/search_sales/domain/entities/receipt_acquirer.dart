enum ReceiptAcquirer {
  rede(
    r'\b(?:laranjinha|redecard)\b|^\s*rede\s*$',
    r'\b(?:rede|redecard|laranjinha)\b',
  ),
  getnet(r'\bgetnet\b'),
  cielo(r'\bcielo\b'),
  stone(r'\bstone(?:\s*id)?\b'),
  pagBank(r'\b(?:pag\s*(?:bank|seguro)|moderninha|minizinha)\b'),
  mercadoPago(r'\b(?:mercado\s*pago|point\s*(?:smart|pro))\b'),
  sumUp(r'\bsum\s*up\b'),
  safraPay(r'\bsafra\s*pay\b'),
  infinitePay(r'\binfinite\s*pay\b'),
  sipag(r'\bsipag\b'),
  vero(r'\bvero\b'),
  azulzinha(r'\bazulzinha\b'),
  ton(r'\bton\b'),
  // A numeric BIN on a receipt identifies the card issuer.
  bin(
    r'\bbin\s*smart\b|\b(?:adquirente|maquininha|pos)\s*:?\s*bin\b',
    r'\bbin(?:\s*smart)?\b',
  ),
  sicredi(
    r'\b(?:maquininha|máquina de cartões|maquina de cartoes|adquirente|pos)\s*:?\s*sicredi\b',
    r'\bsicredi\b',
  ),
  picPay(
    r'\b(?:maquininha|adquirente|pos)\s*:?\s*pic\s*pay\b|\bpic\s*pay\s*pj\b',
    r'\bpic\s*pay\b',
  );

  const ReceiptAcquirer(this.receiptPattern, [this.methodPattern]);

  final String receiptPattern;
  final String? methodPattern;

  // Bank names can identify the issuer. Match the terminal or acquirer instead.
  static final _patterns = {
    for (final provider in values)
      provider: RegExp(
        provider.receiptPattern,
        caseSensitive: false,
        multiLine: true,
      ),
  };

  static ReceiptAcquirer? detect(String raw) => values
      .where((provider) => _patterns[provider]!.hasMatch(raw))
      .singleOrNull;

  bool matchesMethod(String description) => RegExp(
    methodPattern ?? receiptPattern,
    caseSensitive: false,
  ).hasMatch(description);
}
