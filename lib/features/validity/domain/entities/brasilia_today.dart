/// Returns Brasília's calendar day for a date picker or validity check.
///
/// The returned local midnight carries calendar fields, not the original instant.
DateTime brasiliaToday({DateTime? now}) {
  final brasilia = (now ?? DateTime.now()).toUtc().subtract(
    const Duration(hours: 3),
  );
  return DateTime(brasilia.year, brasilia.month, brasilia.day);
}
