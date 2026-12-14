import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import '../../../core/formatters.dart';
import '../../theme/themes.dart';
import '../editScreenDialogs/hour_and_quantity_simple_dialog.dart';

/// Card of the edit screen for the dose times and quantities.
///
/// Reads and writes the [MedicineFormCubit] directly, so the list on screen
/// is always the list that will be saved.
class ReminderTimesCard extends StatefulWidget {
  const ReminderTimesCard({super.key, required this.medicineType});

  final String medicineType;

  @override
  State<ReminderTimesCard> createState() => _ReminderTimesCardState();
}

class _ReminderTimesCardState extends State<ReminderTimesCard> {
  bool _expanded = false;

  static const _messages = [
    'Once a day',
    'Twice a day',
    'Three times a day',
    'Four times a day',
    'Five times a day',
    'Six times a day',
    'Seven times a day',
    'Eight times a day',
    'Nine times a day',
    'Ten times a day',
    'Eleven times a day',
    'Twelve times a day',
  ];

  String _message(int timesADay) =>
      timesADay >= 1 && timesADay <= _messages.length
          ? _messages[timesADay - 1]
          : (timesADay == 0 ? 'Only when needed' : '$timesADay times a day');

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>().state;
    final form = context.watch<MedicineFormCubit>().state;
    final count = form.reminderTimes.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Card(
        elevation: 5,
        child: ExpansionTile(
          onExpansionChanged: (expanded) => setState(() => _expanded = expanded),
          title: Text(
            'Reminder Times',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: blackWhiteColor(theme.isDark),
            ),
          ),
          subtitle: _expanded ? const Text('') : Text(_message(count)),
          children: [
            _buildDropdown(count),
            for (var i = 0; i < count; i++)
              _ReminderRow(
                time: form.reminderTimes[i],
                dose: form.dose(i) ?? 0,
                unit: doseUnit(widget.medicineType),
                onTap: () => _openHourAndQuantityDialog(
                    i, form.reminderTimes[i], form.dose(i) ?? 0),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(int count) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.8,
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<int>(
          isExpanded: true,
          hint: Text(_message(count)),
          dropdownStyleData: DropdownStyleData(
            width: MediaQuery.of(context).size.width * 0.7,
            maxHeight: MediaQuery.of(context).size.height * 0.25,
          ),
          onChanged: (times) {
            if (times != null) {
              context.read<MedicineFormCubit>().setTimesPerDay(times);
            }
          },
          items: [
            for (var times = 1; times <= _messages.length; times++)
              DropdownMenuItem<int>(value: times, child: Text(_message(times))),
          ],
        ),
      ),
    );
  }

  Future<void> _openHourAndQuantityDialog(
      int index, DateTime time, int quantity) async {
    final result = await showDialog<(DateTime, int)>(
      context: context,
      builder: (_) => HourAndQuantitySimpleDialog(
        initialDateTime: time,
        initialQuantity: quantity,
      ),
    );
    if (result == null || !mounted) return; // cancelled
    final (newTime, newQuantity) = result;
    context.read<MedicineFormCubit>().setReminder(index, newTime, newQuantity);
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.time,
    required this.dose,
    required this.unit,
    required this.onTap,
  });

  final DateTime time;
  final int dose;
  final String unit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8.0, left: 16.0, right: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              formatTime12(time),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Take $dose $unit',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
