import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/dates.dart';
import '../../data/models/medicine.dart';
import 'medicine_form_state.dart';

export 'medicine_form_state.dart';

/// Holds the medicine being created or edited across several screens.
/// Saving is done by [MedicinesBloc]; this cubit only collects the answers.
class MedicineFormCubit extends Cubit<MedicineFormState> {
  MedicineFormCubit() : super(MedicineFormState.initial());

  // ------------------------------------------------------- start / load --

  void startNew(int id) => emit(MedicineFormState.initial().copyWith(id: id));

  /// Gives the medicine being created its id (keeps the other answers).
  void assignId(int id) => emit(state.copyWith(id: id));

  void loadFrom(Medicine medicine) =>
      emit(MedicineFormState.fromMedicine(medicine));

  void reset() => emit(MedicineFormState.initial());

  // --------------------------------------------------------------- what --

  void setName(String name) => emit(state.copyWith(name: name));

  void setType(String type, String imagePath) =>
      emit(state.copyWith(type: type, imagePath: imagePath));

  void setComplains(String value) => emit(state.copyWith(complains: value));

  // ------------------------------------------------------- how often --

  /// Removes any repeat rule.
  void clearRecurrence() => emit(_withRule());

  /// 'Everyday' or 'EveryTwoDays'.
  void setDaysOfMedicine(String value) => emit(_withRule(daysOfMedicine: value));

  void setWeekdays(Set<int> weekdays) =>
      emit(_withRule(daysOfTheWeek: Set.unmodifiable(weekdays)));

  void setEveryXDays(int days) => emit(_withRule(everyXDays: days));

  void setEveryXWeeks(int weeks) => emit(_withRule(everyXWeeks: weeks));

  void setEveryXMonths(int months) => emit(_withRule(everyXMonths: months));

  /// Only one rule can be active, so setting one clears the others.
  MedicineFormState _withRule({
    String daysOfMedicine = '',
    Set<int> daysOfTheWeek = const {},
    int everyXDays = 0,
    int everyXWeeks = 0,
    int everyXMonths = 0,
  }) =>
      state.copyWith(
        daysOfMedicine: daysOfMedicine,
        daysOfTheWeek: daysOfTheWeek,
        everyXDays: everyXDays,
        everyXWeeks: everyXWeeks,
        everyXMonths: everyXMonths,
      );

  // ------------------------------------------------------- doses/times --

  /// Sets the number of doses per day. Existing times/doses are kept; new
  /// ones start at "now" with quantity 1.
  void setTimesPerDay(int count) {
    final times = List<DateTime>.of(state.reminderTimes);
    final doses = List<int>.of(state.doses);
    final now = DateTime.now();
    while (times.length < count) {
      times.add(DateTime(now.year, now.month, now.day, now.hour, now.minute));
    }
    while (doses.length < count) {
      doses.add(1);
    }
    emit(state.copyWith(
      timesPerDay: count,
      reminderTimes: List.unmodifiable(times.take(count)),
      doses: List.unmodifiable(doses.take(count)),
    ));
  }

  /// Clears all doses.
  void clearDoses() =>
      emit(state.copyWith(timesPerDay: 0, reminderTimes: const [], doses: const []));

  void setReminderTime(int index, DateTime time) {
    if (index >= state.reminderTimes.length) setTimesPerDay(index + 1);
    final times = List<DateTime>.of(state.reminderTimes)..[index] = time;
    emit(state.copyWith(reminderTimes: List.unmodifiable(times)));
  }

  void setDose(int index, int quantity) {
    if (index >= state.doses.length) setTimesPerDay(index + 1);
    final doses = List<int>.of(state.doses)..[index] = quantity;
    emit(state.copyWith(doses: List.unmodifiable(doses)));
  }

  void setReminder(int index, DateTime time, int quantity) {
    setReminderTime(index, time);
    setDose(index, quantity);
  }

  // ------------------------------------------------------------ dates --

  void setStartDate(DateTime date) =>
      emit(state.copyWith(startDate: DateTime.utc(date.year, date.month, date.day)));

  /// Sets the last day of the treatment and ticks "treatment duration".
  void setEndDate(DateTime date) => emit(state.copyWith(
        endDate: isNoEndDate(date) ? kNoEndDate : DateTime.utc(date.year, date.month, date.day),
        durationSet: true,
      ));

  void setDurationDays(int days) =>
      setEndDate(state.startDate.add(Duration(days: days)));

  void setOngoing() => setEndDate(kNoEndDate);

  // ----------------------------------------------------------- refill --

  /// [quantity] 0 or less turns quantity tracking off (-1).
  void setQuantity(int quantity) =>
      emit(state.copyWith(quantity: quantity <= 0 ? -1 : quantity));

  void setRefillThreshold(int threshold) =>
      emit(state.copyWith(refillThreshold: threshold, refillSet: true));

  // ---------------------------------------------------- instructions --

  void setFoodInstructions(String value) =>
      emit(state.copyWith(foodInstructions: value));

  void setComments(String value) => emit(state.copyWith(comments: value));

  void markInstructionsSet() => emit(state.copyWith(instructionsSet: true));
}
