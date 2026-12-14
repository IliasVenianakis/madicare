import 'package:equatable/equatable.dart';

import '../../core/dates.dart';
import 'syncable.dart';

/// A medicine of the user together with its schedule.
class Medicine extends Equatable implements Syncable<Medicine> {
  const Medicine({
    required this.id,
    required this.owner,
    required this.medicineName,
    required this.medicineType,
    this.daysOfMedicine = '',
    this.daysOfTheWeek = const {},
    this.daysOfEveryXDays = 0,
    this.daysOfEveryXWeeks = 0,
    this.daysOfEveryXMonths = 0,
    this.howManyTimeOnADayTheMedicationWillBe = 0,
    required this.startingDate,
    required this.endingDate,
    this.sumOfMedicine = -1,
    this.sumOfMedicineThatNeedsReminder = -1,
    this.comments = '',
    this.imagePath = '',
    this.specificInstructionsForMedication = '',
    this.complains = '',
    this.dateTimeList = const [],
    this.pillList = const [],
    this.updatedAt = 0,
    this.dirty = true,
  });

  @override
  final int id;

  /// E-mail of the user (`currentUser` in JSON).
  @override
  final String owner;

  final String medicineName;
  final String medicineType;

  /// 'Everyday', 'EveryTwoDays' or '' when another rule is used.
  final String daysOfMedicine;

  /// 1 = Monday ... 7 = Sunday.
  final Set<int> daysOfTheWeek;
  final int daysOfEveryXDays;
  final int daysOfEveryXWeeks;
  final int daysOfEveryXMonths;
  final int howManyTimeOnADayTheMedicationWillBe;
  final DateTime startingDate;

  /// [kNoEndDate] means ongoing treatment.
  final DateTime endingDate;

  /// -1 means "quantity not tracked".
  final int sumOfMedicine;

  /// Refill reminder threshold, -1 when off.
  final int sumOfMedicineThatNeedsReminder;
  final String comments;
  final String imagePath;

  /// 'Before food', 'While eating', 'After food' or ''.
  final String specificInstructionsForMedication;

  /// Side effects noted by the user.
  final String complains;

  /// Time of day of every dose (only hour and minute are used).
  final List<DateTime> dateTimeList;

  /// Quantity of every dose, same length as [dateTimeList].
  final List<int> pillList;

  @override
  final int updatedAt;

  @override
  final bool dirty;

  bool get tracksQuantity => sumOfMedicine != -1;
  bool get hasRefillReminder => tracksQuantity && sumOfMedicineThatNeedsReminder >= 0;
  bool get isOngoing => isNoEndDate(endingDate);

  /// Number of doses per day that actually have a time and a quantity.
  int get doseCount {
    final n = dateTimeList.length < pillList.length
        ? dateTimeList.length
        : pillList.length;
    return n;
  }

  Medicine copyWith({
    int? id,
    String? owner,
    String? medicineName,
    String? medicineType,
    String? daysOfMedicine,
    Set<int>? daysOfTheWeek,
    int? daysOfEveryXDays,
    int? daysOfEveryXWeeks,
    int? daysOfEveryXMonths,
    int? howManyTimeOnADayTheMedicationWillBe,
    DateTime? startingDate,
    DateTime? endingDate,
    int? sumOfMedicine,
    int? sumOfMedicineThatNeedsReminder,
    String? comments,
    String? imagePath,
    String? specificInstructionsForMedication,
    String? complains,
    List<DateTime>? dateTimeList,
    List<int>? pillList,
    int? updatedAt,
    bool? dirty,
  }) {
    return Medicine(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      medicineName: medicineName ?? this.medicineName,
      medicineType: medicineType ?? this.medicineType,
      daysOfMedicine: daysOfMedicine ?? this.daysOfMedicine,
      daysOfTheWeek: daysOfTheWeek ?? this.daysOfTheWeek,
      daysOfEveryXDays: daysOfEveryXDays ?? this.daysOfEveryXDays,
      daysOfEveryXWeeks: daysOfEveryXWeeks ?? this.daysOfEveryXWeeks,
      daysOfEveryXMonths: daysOfEveryXMonths ?? this.daysOfEveryXMonths,
      howManyTimeOnADayTheMedicationWillBe:
          howManyTimeOnADayTheMedicationWillBe ??
              this.howManyTimeOnADayTheMedicationWillBe,
      startingDate: startingDate ?? this.startingDate,
      endingDate: endingDate ?? this.endingDate,
      sumOfMedicine: sumOfMedicine ?? this.sumOfMedicine,
      sumOfMedicineThatNeedsReminder:
          sumOfMedicineThatNeedsReminder ?? this.sumOfMedicineThatNeedsReminder,
      comments: comments ?? this.comments,
      imagePath: imagePath ?? this.imagePath,
      specificInstructionsForMedication: specificInstructionsForMedication ??
          this.specificInstructionsForMedication,
      complains: complains ?? this.complains,
      dateTimeList: dateTimeList ?? this.dateTimeList,
      pillList: pillList ?? this.pillList,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
    );
  }

  @override
  Medicine touched(int timestampMs) =>
      copyWith(updatedAt: timestampMs, dirty: true);

  @override
  Medicine synced() => copyWith(dirty: false);

  // ---------------------------------------------------------------- JSON --

  /// Fields shared by the local file and Firestore.
  Map<String, dynamic> _commonFields() => {
        'id': id,
        'medicineName': medicineName,
        'medicineType': medicineType,
        'daysOfMedicine': daysOfMedicine,
        'daysOfTheWeek': (daysOfTheWeek.toList()..sort()),
        'daysOfEveryXDays': daysOfEveryXDays,
        'daysOfEveryXWeeks': daysOfEveryXWeeks,
        'daysOfEveryXMonths': daysOfEveryXMonths,
        'howManyTimeOnADayTheMedicationWillBe':
            howManyTimeOnADayTheMedicationWillBe,
        'startingDate': startingDate.toIso8601String(),
        'endingDate': endingDate.toIso8601String(),
        'sumOfMedicine': sumOfMedicine,
        'sumOfMedicineThatNeedsReminder': sumOfMedicineThatNeedsReminder,
        'comments': comments,
        'imagePath': imagePath,
        'specificInstructionsForMedication': specificInstructionsForMedication,
        'dateTimeList': dateTimeList.map((d) => d.toIso8601String()).toList(),
        'pillList': pillList,
        // Written under both names: the local file reads 'complaints',
        // Firestore and the clinician website read 'complains'.
        'complains': complains,
        'complaints': complains,
        'updatedAt': updatedAt,
      };

  Map<String, dynamic> toJson() => {
        ..._commonFields(),
        'currentUser': owner,
        'dirty': dirty,
      };

  Map<String, dynamic> toFirestore() => _commonFields();

  factory Medicine.fromJson(Map<String, dynamic> json) =>
      _fromMap(json, owner: json['currentUser'] as String? ?? '');

  /// Firestore documents have no owner field; the owner is the parent doc.
  /// Everything coming from Firestore is by definition in step with it.
  factory Medicine.fromFirestore(Map<String, dynamic> data, String owner) =>
      _fromMap(data, owner: owner).synced();

  static Medicine _fromMap(Map<String, dynamic> m, {required String owner}) {
    final times = _dateList(m['dateTimeList']);
    var pills = _intList(m['pillList']);
    // One quantity per time; extra entries are ignored.
    if (times.isNotEmpty && pills.length > times.length) {
      pills = pills.sublist(0, times.length);
    }
    return Medicine(
      id: _int(m['id']),
      owner: owner,
      medicineName: m['medicineName'] as String? ?? '',
      medicineType: m['medicineType'] as String? ?? '',
      daysOfMedicine: m['daysOfMedicine'] as String? ?? '',
      daysOfTheWeek: _intList(m['daysOfTheWeek']).toSet(),
      daysOfEveryXDays: _int(m['daysOfEveryXDays']),
      daysOfEveryXWeeks: _int(m['daysOfEveryXWeeks']),
      daysOfEveryXMonths: _int(m['daysOfEveryXMonths']),
      howManyTimeOnADayTheMedicationWillBe:
          _int(m['howManyTimeOnADayTheMedicationWillBe']),
      startingDate: _date(m['startingDate']) ?? todayAsStoredDate(),
      endingDate: _date(m['endingDate']) ?? kNoEndDate,
      sumOfMedicine: _int(m['sumOfMedicine'], fallback: -1),
      sumOfMedicineThatNeedsReminder:
          _int(m['sumOfMedicineThatNeedsReminder'], fallback: -1),
      comments: m['comments'] as String? ?? '',
      imagePath: m['imagePath'] as String? ?? '',
      specificInstructionsForMedication:
          m['specificInstructionsForMedication'] as String? ?? '',
      complains:
          (m['complains'] ?? m['complaints']) as String? ?? '',
      dateTimeList: times,
      pillList: pills,
      updatedAt: _int(m['updatedAt']),
      // No flag: treat as not uploaded yet, so the sync pushes it.
      dirty: m['dirty'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
        id,
        owner,
        medicineName,
        medicineType,
        daysOfMedicine,
        daysOfTheWeek,
        daysOfEveryXDays,
        daysOfEveryXWeeks,
        daysOfEveryXMonths,
        howManyTimeOnADayTheMedicationWillBe,
        startingDate,
        endingDate,
        sumOfMedicine,
        sumOfMedicineThatNeedsReminder,
        comments,
        imagePath,
        specificInstructionsForMedication,
        complains,
        dateTimeList,
        pillList,
        updatedAt,
        dirty,
      ];
}

// Tolerant parsing helpers (Firestore can return num, files strings).
int _int(Object? v, {int fallback = 0}) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

DateTime? _date(Object? v) {
  if (v is String) return DateTime.tryParse(v);
  if (v is DateTime) return v;
  // Firestore Timestamp, without importing cloud_firestore here.
  try {
    final dynamic d = v;
    if (d != null) return d.toDate() as DateTime;
  } catch (_) {}
  return null;
}

List<int> _intList(Object? v) =>
    v is List ? v.map((e) => _int(e)).toList() : <int>[];

List<DateTime> _dateList(Object? v) => v is List
    ? v.map(_date).whereType<DateTime>().toList()
    : <DateTime>[];
