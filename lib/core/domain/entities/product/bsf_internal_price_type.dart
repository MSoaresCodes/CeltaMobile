enum BSFInternalPriceType {
  retail(1),
  wholesale(2),
  ecommerce(3);

  const BSFInternalPriceType(this.code);

  final int code;

  static BSFInternalPriceType? fromCode(int code) =>
      values.where((type) => type.code == code).firstOrNull;
}
