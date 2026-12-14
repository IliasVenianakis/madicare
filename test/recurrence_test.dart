import 'package:flutter_test/flutter_test.dart';
import 'package:medicare/core/dates.dart';
import 'package:medicare/data/models/medicine.dart';
import 'package:medicare/notifications/recurrence.dart';

Medicine _med({
  String daysOfMedicine = '',
  Set<int> weekdays = const {},
  int everyXDays = 0,
  int everyXWeeks = 0,
  int everyXMonths = 0,
  DateTime? start,
  DateTime? end,
}) =>
    Medicine(
      id: 1,
      owner: 'a@b.c',
      medicineName: 'Test',
      medicineType: 'Pill',
      daysOfMedicine: daysOfMedicine,
      daysOfTheWeek: weekdays,
      daysOfEveryXDays: everyXDays,
      daysOfEveryXWeeks: everyXWeeks,
      daysOfEveryXMonths: everyXMonths,
      startingDate: start ?? DateTime.utc(2026, 1, 30),
      endingDate: end ?? kNoEndDate,
      dateTimeList: [DateTime(2026, 1, 1, 9, 0)],
      pillList: const [1],
    );

List<String> _days(Medicine m, DateTime from, int limit) => Recurrence.of(m)
    .nextDays(from: from, start: m.startingDate, end: m.endingDate, limit: limit)
    .map((d) => '${d.month}/${d.day}')
    .toList();

void main() {
  test('every two days keeps the rhythm across month ends', () {
    final m = _med(daysOfMedicine: 'EveryTwoDays', start: DateTime.utc(2026, 1, 29));
    expect(_days(m, DateTime(2026, 1, 29), 4), ['1/29', '1/31', '2/2', '2/4']);
  });

  test('every 3 weeks counts from the start date', () {
    final m = _med(everyXWeeks: 3, start: DateTime.utc(2026, 3, 2));
    expect(_days(m, DateTime(2026, 3, 1), 3), ['3/2', '3/23', '4/13']);
  });

  test('every 5 days', () {
    final m = _med(everyXDays: 5, start: DateTime.utc(2026, 12, 30));
    expect(_days(m, DateTime(2026, 12, 30), 3), ['12/30', '1/4', '1/9']);
  });

  test('every 2 months on day 31 falls back to the last day of the month', () {
    final m = _med(everyXMonths: 2, start: DateTime.utc(2026, 12, 31));
    expect(_days(m, DateTime(2026, 12, 31), 3), ['12/31', '2/28', '4/30']);
  });

  test('weekdays and end date are respected', () {
    final m = _med(
      weekdays: {1, 3}, // Mon, Wed
      start: DateTime.utc(2026, 12, 14), // Monday
      end: DateTime.utc(2026, 12, 21),
    );
    expect(_days(m, DateTime(2026, 12, 14), 10), ['12/14', '12/16', '12/21']);
  });

  test('nothing before the start date', () {
    final m = _med(daysOfMedicine: 'Everyday', start: DateTime.utc(2026, 12, 20));
    expect(
        Recurrence.of(m).occursOn(DateTime(2026, 12, 19),
            start: m.startingDate, end: m.endingDate),
        isFalse);
  });

  test('legacy firestore pillList with duplicates is repaired', () {
    final m = Medicine.fromFirestore({
      'id': 7,
      'medicineName': 'X',
      'medicineType': 'Pill',
      'startingDate': '2026-01-01T00:00:00.000Z',
      'endingDate': '2099-11-30T00:00:00.000Z',
      'dateTimeList': ['2026-01-01T08:00:00.000', '2026-01-01T20:00:00.000'],
      'pillList': [1, 2, 1, 2],
    }, 'a@b.c');
    expect(m.pillList, [1, 2]);
    expect(m.dirty, isFalse);
  });
}
