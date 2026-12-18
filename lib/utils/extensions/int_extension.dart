extension HundredthsFormatting on int {
  /// Formats integer hundredths as an ungrouped decimal for numeric input.
  String formatHundredths() =>
      '${this ~/ 100}.${(this % 100).toString().padLeft(2, '0')}';
}
