/// Khoảng ngày từ [start] đến [end] (bao gồm hai đầu).
class DateRange {
  DateRange({required this.start, required this.end})
    : assert(
        !_dateOnly(start).isAfter(_dateOnly(end)),
        'start must be on or before end',
      );

  final DateTime start;
  final DateTime end;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  factory DateRange.normalized({
    required DateTime start,
    required DateTime end,
  }) {
    final s = _dateOnly(start);
    final e = _dateOnly(end);
    if (s.isAfter(e)) return DateRange(start: e, end: s);
    return DateRange(start: s, end: e);
  }

  int get dayCount => end.difference(start).inDays + 1;

  bool contains(DateTime date) {
    final d = _dateOnly(date);
    return !d.isBefore(start) && !d.isAfter(end);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DateRange &&
        other.start.year == start.year &&
        other.start.month == start.month &&
        other.start.day == start.day &&
        other.end.year == end.year &&
        other.end.month == end.month &&
        other.end.day == end.day;
  }

  @override
  int get hashCode => Object.hash(
    start.year,
    start.month,
    start.day,
    end.year,
    end.month,
    end.day,
  );

  @override
  String toString() =>
      'DateRange(${start.year}-${start.month}-${start.day} → '
      '${end.year}-${end.month}-${end.day})';
}
