final _datePattern = RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$');

DateTime decodePaymentChangeDate(Object? value) {
  if (value is! String || !_datePattern.hasMatch(value)) {
    throw const FormatException('Expected a payment date in YYYY-MM-DD format');
  }
  final date = DateTime.tryParse('${value}T00:00:00Z');
  if (date == null || date.year < 1 || encodePaymentChangeDate(date) != value) {
    throw const FormatException('Invalid payment date');
  }
  return date;
}

String encodePaymentChangeDate(DateTime date) {
  if (date.year < 1 || date.year > 9999) {
    throw const FormatException('Invalid payment date year');
  }
  return date.toIso8601String().substring(0, 10);
}
