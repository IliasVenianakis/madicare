/// Small, pure formatting helpers.
library;

/// 'AM' for 00:00-11:59, otherwise 'PM'.
String amPm(int hour) => hour < 12 ? 'AM' : 'PM';

/// 24h hour -> 12h hour (0 -> 12, 13 -> 1).
int hour12(int hour) {
  if (hour == 0) return 12;
  if (hour > 12) return hour - 12;
  return hour;
}

/// "08:05 PM"
String formatTime12(DateTime time) =>
    '${hour12(time.hour).toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')} ${amPm(time.hour)}';

/// Unit shown next to a dose for every medicine type.
String doseUnit(String medicineType) {
  switch (medicineType) {
    case 'Pill':
      return 'pill(s)';
    case 'Injection':
    case 'Solution (liquid)':
      return 'mL';
    case 'Drops':
      return 'drop(s)';
    case 'Inhaler':
      return 'puff(s)';
    case 'Powder':
      return 'packet(s)';
    case 'Other':
      return 'medicine';
    default:
      return '';
  }
}

const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// 1 = Monday ... 7 = Sunday
String weekdayName(int weekday) =>
    weekday >= 1 && weekday <= 7 ? weekdayNames[weekday - 1] : 'Unknown';
