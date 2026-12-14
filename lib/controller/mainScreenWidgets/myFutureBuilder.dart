import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/medicines/medicines_bloc.dart';
import '../../data/models/medicine.dart';
import '../../notifications/recurrence.dart';
import 'contentsOfTheFututer.dart';

/// Medicines to take on [selectedDay].
///
/// Uses the same [Recurrence] as the reminders, so the home screen shows
/// exactly the days on which the reminders ring.
class MedicinesOfDay extends StatelessWidget {
  const MedicinesOfDay({super.key, required this.selectedDay});

  final DateTime selectedDay;

  static List<Medicine> forDay(List<Medicine> all, DateTime day) => all
      .where((m) => Recurrence.of(m)
          .occursOn(day, start: m.startingDate, end: m.endingDate))
      .toList();

  Widget _dayList(List<Medicine> all) {
    final today = forDay(all, selectedDay);
    return today.isEmpty ? const MyColumn() : MySizeBox(itemsBeforeSelectedDay: today);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MedicinesBloc, MedicinesState>(
      builder: (context, state) => switch (state.status) {
        MedicinesStatus.initial ||
        MedicinesStatus.loading =>
          const Center(child: CircularProgressIndicator()),
        MedicinesStatus.failure =>
          Text(state.error ?? 'Could not read the medicines'),
        MedicinesStatus.ready => _dayList(state.items),
      },
    );
  }
}
