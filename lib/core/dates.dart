/// Date helpers shared by the models, the recurrence rules and the UI.
library;

/// Sentinel for "ongoing treatment" / "no appointment".
/// `DateTime.utc(2100, 0, 0)` normalises to 2099-11-30 00:00 UTC.
final DateTime kNoEndDate = DateTime.utc(2100, 0, 0);

bool isNoEndDate(DateTime date) =>
    date.year == kNoEndDate.year &&
    date.month == kNoEndDate.month &&
    date.day == kNoEndDate.day;

/// Calendar day of [date] as a UTC midnight value.
/// Using UTC for day arithmetic avoids daylight-saving surprises
/// (a "day" in local time can be 23 or 25 hours long).
DateTime dayOf(DateTime date) => DateTime.utc(date.year, date.month, date.day);

/// Whole calendar days from [from] to [to] (negative if [to] is earlier).
int daysBetween(DateTime from, DateTime to) =>
    dayOf(to).difference(dayOf(from)).inDays;

bool sameCalendarDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

int daysInMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;

/// Today's date at local midnight, stored as UTC midnight like the
/// questionnaire always did.
DateTime todayAsStoredDate() {
  final now = DateTime.now();
  return DateTime.utc(now.year, now.month, now.day);
}
