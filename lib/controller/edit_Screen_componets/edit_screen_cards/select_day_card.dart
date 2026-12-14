import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../theme/themes.dart';
import '../editScreenDialogs/select_day_patern_dialog.dart';
import '../editScreenDialogs/select_days_dialog.dart';
import '../editScreenDialogs/select_integer_factory_dialog.dart';

/// A card widget for selecting medication schedule, including:
/// - Start and end date
/// - Duration (ongoing or fixed number of days)
/// - Specific days, intervals, or every day
class SelectDaysCard extends StatefulWidget {
  String whatDay;                // Type of schedule (Everyday, interval, etc.)
  Set<int> daysOfTheWeek;        // Selected days of the week
  int everyXday;                 // Interval in days
  int everyXweek;                // Interval in weeks
  int everyXmonth;               // Interval in months
  DateTime endingDate;           // Medication ending date
  DateTime startingDate;         // Medication starting date

  SelectDaysCard({
    super.key,
    required this.daysOfTheWeek,
    required this.whatDay,
    required this.everyXday,
    required this.everyXweek,
    required this.everyXmonth,
    required this.endingDate,
    required this.startingDate,
  });

  @override
  State<SelectDaysCard> createState() => _SelectDaysCardState();
}

// Global variable to store the difference in days (used for duration display)
late int differenceInDays;

class _SelectDaysCardState extends State<SelectDaysCard> {
  late int radioDaysValue;         // Controls selected type of days (every day, specific days, interval)
  late int radioValue;             // Controls duration (ongoing vs fixed number of days)
  late bool scheduleTimesTileState; // Tracks expansion state of the tile

  /// Calculate difference in days between start and end dates
  int calculateDateDifference(DateTime startingDate, DateTime endingDate) {
    return endingDate.difference(startingDate).inDays;
  }

  /// Map integer to weekday name
  String getDaysOfTheWeek(int dayNumber) {
    switch (dayNumber) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return 'Unknown';
    }
  }

  /// Returns a set of selected days of the week
  Set<int> calculateSchedule2() => widget.daysOfTheWeek;

  /// Calculate schedule interval in days
  int calculateSchedule(String whatDay, int everyXday, int everyXweek, int everyXmonth) {
    int result = 0;

    if (whatDay == 'Everyday') result = 1;
    if (whatDay == 'EveryTwoDays') result = 2;

    if (everyXday > 0) result = everyXday;
    else if (everyXweek > 0) result = everyXweek * 7;
    else if (everyXmonth > 0) result = everyXmonth * 30;

    return result;
  }

  /// Build text to display selected days
  Widget daysReturn() {
    if (!scheduleTimesTileState) {
      int scheduleInterval = calculateSchedule(widget.whatDay, widget.everyXday,
          widget.everyXweek, widget.everyXmonth);

      if (scheduleInterval != 0) {
        return Text('Every $scheduleInterval day(s)');
      } else {
        return Wrap(
          children: <Widget>[
            const Text('Every '),
            for (var day in calculateSchedule2()) Text('${getDaysOfTheWeek(day)} '),
          ],
        );
      }
    } else {
      return const Text('');
    }
  }

  /// Determine radio button for day type
  int radioDaysDurationValue() {
    if (widget.whatDay == 'Everyday') return 1;
    if (widget.daysOfTheWeek.isNotEmpty) return 2;
    return 3;
  }

  /// Determine radio button for duration type
  int radioDurationValue() {
    DateTime ongoingDate = DateTime.utc(2100, 0, 0);
    if (widget.endingDate.isAtSameMomentAs(ongoingDate)) {
      differenceInDays = 0;
      return 1;
    } else {
      differenceInDays = calculateDateDifference(widget.startingDate, widget.endingDate);
      return 2;
    }
  }

  @override
  void initState() {
    super.initState();
    radioValue = radioDurationValue();
    scheduleTimesTileState = widget.daysOfTheWeek.isNotEmpty;
    radioDaysValue = radioDaysDurationValue();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Card(
        elevation: 5,
        child: ExpansionTile(
          title: Text(
            'Schedule',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark),
            ),
          ),
          subtitle: daysReturn(),
          onExpansionChanged: (expanded) => setState(() => scheduleTimesTileState = expanded),
          children: <Widget>[
            // Display start date
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                      text: 'Start date: ',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark))),
                  TextSpan(
                      text:
                      '${widget.startingDate.month}-${widget.startingDate.day}-${widget.startingDate.year}',
                      style: TextStyle(
                          color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark))),
                ],
              ),
            ),
            const Divider(height: 1, color: Colors.black),

            // Duration selection
            _buildDurationSection(),

            // Days selection
            _buildDaysSection(),
          ],
        ),
      ),
    );
  }

  /// Duration selection section with radio buttons
  Widget _buildDurationSection() {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Duration'),
          Row(
            children: [
              Radio(
                value: 1,
                groupValue: radioValue,
                onChanged: (value) {
                  setState(() {
                    widget.endingDate = DateTime.utc(2100, 0, 0);
                    radioValue = value!;
                    differenceInDays = 0;
                    context.read<MedicineFormCubit>().setEndDate(widget.endingDate);
                  });
                },
              ),
              const Text('Ongoing treatment'),
            ],
          ),
          Row(
            children: [
              Radio(
                value: 2,
                groupValue: radioValue,
                onChanged: (value) async {
                  await openDialogDurationOfMedicine(context, widget.startingDate);
                  setState(() {
                    widget.endingDate = context.read<MedicineFormCubit>().state.endDate;
                    radioValue = widget.endingDate == DateTime.utc(2100, 0, 0) ? 1 : 2;
                    differenceInDays =
                        calculateDateDifference(widget.startingDate, widget.endingDate);
                  });
                },
              ),
              differenceInDays == 0
                  ? const Text('Number of days')
                  : Text('Number of days $differenceInDays'),
            ],
          ),
          const Divider(height: 1, color: Colors.black),
        ],
      ),
    );
  }

  /// Days selection section with radio buttons
  Widget _buildDaysSection() {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Days'),
          _buildDayRadio(1, 'Every day', () {
            widget.whatDay = 'Everyday';
            widget.everyXday = 0;
            widget.daysOfTheWeek = {};
            widget.everyXweek = 0;
            widget.everyXmonth = 0;
            context.read<MedicineFormCubit>().setDaysOfMedicine('Everyday');
          }),
          _buildDayRadio(2, 'Specific days of the week', () async {
            await openDialogSelectDay(context);
            final selectedDays = context.read<MedicineFormCubit>().state.daysOfTheWeek;
            if (selectedDays.isNotEmpty) {
              widget.whatDay = '';
              widget.daysOfTheWeek = selectedDays;
              widget.everyXday = 0;
              widget.everyXweek = 0;
              widget.everyXmonth = 0;
              context.read<MedicineFormCubit>().setWeekdays(widget.daysOfTheWeek);
            }
          }),
          _buildDayRadio(3, 'Days interval', () async {
            await openDialogSelectDayPattern(context);
            final everyXDays = context.read<MedicineFormCubit>().state.everyXDays;
            if (everyXDays != 0) {
              widget.whatDay = '';
              widget.everyXday = everyXDays;
              widget.daysOfTheWeek = {};
              widget.everyXweek = 0;
              widget.everyXmonth = 0;
              context.read<MedicineFormCubit>().setEveryXDays(everyXDays);
            }
          }),
        ],
      ),
    );
  }

  /// Helper to build a day-selection radio row
  Widget _buildDayRadio(int value, String label, VoidCallback onSelected) {
    return Row(
      children: [
        Radio(
          value: value,
          groupValue: radioDaysValue,
          onChanged: (val) {
            setState(() {
              radioDaysValue = value;
              onSelected();
            });
          },
        ),
        Text(label),
      ],
    );
  }

  /// Dialog to select duration in days
  Future<void> openDialogDurationOfMedicine(BuildContext context, DateTime startDate) async {
    int? result = await showDialog(
      context: context,
      builder: (context) => SelecterOfMedicineDurationDialog.fromDateTime(
        initialDuration: startDate,
        title: 'Set number of days (from start)',
        subText: '',
      ),
    );
    if (result != null) {
      context.read<MedicineFormCubit>().setEndDate(startDate.add(Duration(days: result)));
    }
  }

  /// Dialog to select specific days
  Future<void> openDialogSelectDay(BuildContext context) async {
    await showDialog(context: context, builder: (context) => SelectDaysDialog());
  }

  /// Dialog to select day interval pattern
  Future<void> openDialogSelectDayPattern(BuildContext context) async {
    await showDialog(context: context, builder: (context) => SelectDayPaternDialog());
  }
}
