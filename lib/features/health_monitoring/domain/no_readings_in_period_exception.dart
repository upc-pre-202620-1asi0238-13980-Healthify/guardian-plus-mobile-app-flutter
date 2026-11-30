/// The platform found no vital sign readings in the period a report was asked for.
class NoReadingsInPeriodException implements Exception {
  final String message;

  const new(this.message);

  @override
  String toString() => message;
}
