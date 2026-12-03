import 'package:equatable/equatable.dart';

class ValidityDate extends Equatable implements Comparable<ValidityDate> {
  final int year;
  final int month;
  final int day;

  factory ValidityDate(int year, int month, int day) {
    RangeError.checkValueInInterval(year, 1, 9999, 'year');
    RangeError.checkValueInInterval(month, 1, 12, 'month');
    RangeError.checkValueInInterval(
      day,
      1,
      DateTime.utc(year, month + 1, 0).day,
      'day',
    );
    return ValidityDate._(year, month, day);
  }

  const ValidityDate._(this.year, this.month, this.day);

  /// Reads the calendar date in the input's own time zone.
  factory ValidityDate.fromDateTime(DateTime date) =>
      ValidityDate(date.year, date.month, date.day);

  int get _sortKey => year * 10000 + month * 100 + day;

  @override
  int compareTo(ValidityDate other) => _sortKey.compareTo(other._sortKey);

  @override
  List<Object?> get props => [year, month, day];
}
