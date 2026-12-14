import '../core/dates.dart';
import '../data/models/medicine.dart';

enum RecurrenceKind {
  /// Every day.
  daily,

  /// Specific days of the week (Mon, Wed...).
  weekdays,

  /// Every N days counted from the start date (also "every N weeks").
  everyNDays,

  /// Every N months on the same day of the month as the start date.
  everyNMonths,

  /// "Only when needed": no reminders.
  none,
}

/// The repeat rule of a medicine, decided once from the stored fields and
/// used by BOTH the home screen ("which medicines today?") and the
/// notification scheduler, so the two can never disagree again.
class Recurrence {
  const Recurrence._(this.kind, {this.interval = 1, this.weekdays = const {}});

  factory Recurrence.of(Medicine m) {
    if (m.daysOfMedicine == 'Everyday') return const Recurrence._(RecurrenceKind.daily);
    if (m.daysOfMedicine == 'EveryTwoDays') {
      return const Recurrence._(RecurrenceKind.everyNDays, interval: 2);
    }
    if (m.daysOfTheWeek.isNotEmpty) {
      return m.daysOfTheWeek.length == 7
          ? const Recurrence._(RecurrenceKind.daily)
          : Recurrence._(RecurrenceKind.weekdays, weekdays: m.daysOfTheWeek);
    }
    if (m.daysOfEveryXMonths > 0) {
      return Recurrence._(RecurrenceKind.everyNMonths,
          interval: m.daysOfEveryXMonths);
    }
    if (m.daysOfEveryXWeeks > 0) {
      return Recurrence._(RecurrenceKind.everyNDays,
          interval: m.daysOfEveryXWeeks * 7);
    }
    if (m.daysOfEveryXDays == 1) return const Recurrence._(RecurrenceKind.daily);
    if (m.daysOfEveryXDays > 1) {
      return Recurrence._(RecurrenceKind.everyNDays, interval: m.daysOfEveryXDays);
    }
    return const Recurrence._(RecurrenceKind.none);
  }

  final RecurrenceKind kind;
  final int interval;
  final Set<int> weekdays;

  /// True when a cron expression can describe the rule exactly, so a single
  /// repeating alarm works forever without the app being opened.
  bool get isCalendarAligned =>
      kind == RecurrenceKind.daily || kind == RecurrenceKind.weekdays;

  /// Does the rule produce a dose on calendar day [day]?
  /// [start] and [end] are inclusive; an [end] equal to [kNoEndDate] is open.
  bool occursOn(DateTime day, {required DateTime start, required DateTime end}) {
    final d = dayOf(day);
    final s = dayOf(start);
    if (d.isBefore(s)) return false;
    if (!isNoEndDate(end) && d.isAfter(dayOf(end))) return false;

    return switch (kind) {
      RecurrenceKind.none => false,
      RecurrenceKind.daily => true,
      RecurrenceKind.weekdays => weekdays.contains(d.weekday),
      RecurrenceKind.everyNDays => daysBetween(s, d) % interval == 0,
      RecurrenceKind.everyNMonths => _sameDayOfMonth(s, d),
    };
  }

  /// Every [interval] months on the start's day of the month
  /// (31st in a 30-day month -> last day of that month).
  bool _sameDayOfMonth(DateTime s, DateTime d) {
    final months = (d.year - s.year) * 12 + (d.month - s.month);
    if (months % interval != 0) return false;
    final last = daysInMonth(d.year, d.month);
    return d.day == (s.day <= last ? s.day : last);
  }

  /// Calendar days with a dose, from [from] (inclusive) on, at most [limit]
  /// days and never further than [horizonDays] days after [from].
  List<DateTime> nextDays({
    required DateTime from,
    required DateTime start,
    required DateTime end,
    required int limit,
    int horizonDays = 400,
  }) {
    final result = <DateTime>[];
    if (kind == RecurrenceKind.none || limit <= 0) return result;
    var day = dayOf(from).isBefore(dayOf(start)) ? dayOf(start) : dayOf(from);
    final last = dayOf(from).add(Duration(days: horizonDays));
    while (!day.isAfter(last) && result.length < limit) {
      if (!isNoEndDate(end) && day.isAfter(dayOf(end))) break;
      if (occursOn(day, start: start, end: end)) result.add(day);
      day = day.add(const Duration(days: 1)); // UTC: always 24h
    }
    return result;
  }

  /// Human readable summary used by the screens.
  String describe() => switch (kind) {
        RecurrenceKind.none => 'Only when needed',
        RecurrenceKind.daily => 'Every day',
        RecurrenceKind.weekdays =>
          'Every ${(weekdays.toList()..sort()).map(_short).join(', ')}',
        RecurrenceKind.everyNDays => interval % 7 == 0
            ? 'Every ${interval ~/ 7} week(s)'
            : 'Every $interval days',
        RecurrenceKind.everyNMonths => 'Every $interval month(s)',
      };

  static String _short(int weekday) =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][weekday - 1];
}
