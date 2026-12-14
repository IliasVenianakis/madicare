import 'package:equatable/equatable.dart';

import '../../core/dates.dart';
import '../../data/models/medicine.dart';

/// Medicine being created (questionnaire) or edited (edit screen).
///
/// Immutable: every change produces a new object, so the screens that show
/// it rebuild by themselves.
class MedicineFormState extends Equatable {
  const MedicineFormState({
    this.id = 0,
    this.isEditing = false,
    this.name = '',
    this.type = '',
    this.imagePath = '',
    this.daysOfMedicine = '',
    this.daysOfTheWeek = const {},
    this.everyXDays = 0,
    this.everyXWeeks = 0,
    this.everyXMonths = 0,
    this.timesPerDay = 0,
    this.reminderTimes = const [],
    this.doses = const [],
    required this.startDate,
    required this.endDate,
    this.quantity = -1,
    this.refillThreshold = -1,
    this.comments = '',
    this.foodInstructions = '',
    this.complains = '',
    this.durationSet = false,
    this.refillSet = false,
    this.instructionsSet = false,
  });

  factory MedicineFormState.initial() =>
      MedicineFormState(startDate: todayAsStoredDate(), endDate: kNoEndDate);

  final int id;
  final bool isEditing;
  final String name;
  final String type;
  final String imagePath;
  final String daysOfMedicine;
  final Set<int> daysOfTheWeek;
  final int everyXDays;
  final int everyXWeeks;
  final int everyXMonths;
  final int timesPerDay;

  /// One entry per dose; same length as [doses].
  final List<DateTime> reminderTimes;
  final List<int> doses;
  final DateTime startDate;
  final DateTime endDate;

  /// -1 = not tracked.
  final int quantity;

  /// -1 = no refill reminder.
  final int refillThreshold;
  final String comments;
  final String foodInstructions;
  final String complains;

  // The three ticks on the "Almost done" screen.
  final bool durationSet;
  final bool refillSet;
  final bool instructionsSet;

  DateTime? reminderTime(int index) =>
      index < reminderTimes.length ? reminderTimes[index] : null;

  int? dose(int index) => index < doses.length ? doses[index] : null;

  Medicine toMedicine(String owner) => Medicine(
        id: id,
        owner: owner,
        medicineName: name,
        medicineType: type,
        imagePath: imagePath,
        daysOfMedicine: daysOfMedicine,
        daysOfTheWeek: daysOfTheWeek,
        daysOfEveryXDays: everyXDays,
        daysOfEveryXWeeks: everyXWeeks,
        daysOfEveryXMonths: everyXMonths,
        howManyTimeOnADayTheMedicationWillBe: reminderTimes.length,
        dateTimeList: List.unmodifiable(reminderTimes),
        pillList: List.unmodifiable(doses),
        startingDate: startDate,
        endingDate: endDate,
        sumOfMedicine: quantity,
        sumOfMedicineThatNeedsReminder: refillThreshold,
        comments: comments,
        specificInstructionsForMedication: foodInstructions,
        complains: complains,
      );

  factory MedicineFormState.fromMedicine(Medicine m) => MedicineFormState(
        id: m.id,
        isEditing: true,
        name: m.medicineName,
        type: m.medicineType,
        imagePath: m.imagePath,
        daysOfMedicine: m.daysOfMedicine,
        daysOfTheWeek: m.daysOfTheWeek,
        everyXDays: m.daysOfEveryXDays,
        everyXWeeks: m.daysOfEveryXWeeks,
        everyXMonths: m.daysOfEveryXMonths,
        timesPerDay: m.doseCount,
        reminderTimes: m.dateTimeList.take(m.doseCount).toList(),
        doses: m.pillList.take(m.doseCount).toList(),
        startDate: m.startingDate,
        endDate: m.endingDate,
        quantity: m.sumOfMedicine,
        refillThreshold: m.sumOfMedicineThatNeedsReminder,
        comments: m.comments,
        foodInstructions: m.specificInstructionsForMedication,
        complains: m.complains,
        durationSet: true,
        refillSet: m.tracksQuantity,
        instructionsSet: true,
      );

  MedicineFormState copyWith({
    int? id,
    bool? isEditing,
    String? name,
    String? type,
    String? imagePath,
    String? daysOfMedicine,
    Set<int>? daysOfTheWeek,
    int? everyXDays,
    int? everyXWeeks,
    int? everyXMonths,
    int? timesPerDay,
    List<DateTime>? reminderTimes,
    List<int>? doses,
    DateTime? startDate,
    DateTime? endDate,
    int? quantity,
    int? refillThreshold,
    String? comments,
    String? foodInstructions,
    String? complains,
    bool? durationSet,
    bool? refillSet,
    bool? instructionsSet,
  }) {
    return MedicineFormState(
      id: id ?? this.id,
      isEditing: isEditing ?? this.isEditing,
      name: name ?? this.name,
      type: type ?? this.type,
      imagePath: imagePath ?? this.imagePath,
      daysOfMedicine: daysOfMedicine ?? this.daysOfMedicine,
      daysOfTheWeek: daysOfTheWeek ?? this.daysOfTheWeek,
      everyXDays: everyXDays ?? this.everyXDays,
      everyXWeeks: everyXWeeks ?? this.everyXWeeks,
      everyXMonths: everyXMonths ?? this.everyXMonths,
      timesPerDay: timesPerDay ?? this.timesPerDay,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      doses: doses ?? this.doses,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      quantity: quantity ?? this.quantity,
      refillThreshold: refillThreshold ?? this.refillThreshold,
      comments: comments ?? this.comments,
      foodInstructions: foodInstructions ?? this.foodInstructions,
      complains: complains ?? this.complains,
      durationSet: durationSet ?? this.durationSet,
      refillSet: refillSet ?? this.refillSet,
      instructionsSet: instructionsSet ?? this.instructionsSet,
    );
  }

  @override
  List<Object?> get props => [
        id,
        isEditing,
        name,
        type,
        imagePath,
        daysOfMedicine,
        daysOfTheWeek,
        everyXDays,
        everyXWeeks,
        everyXMonths,
        timesPerDay,
        reminderTimes,
        doses,
        startDate,
        endDate,
        quantity,
        refillThreshold,
        comments,
        foodInstructions,
        complains,
        durationSet,
        refillSet,
        instructionsSet,
      ];
}
