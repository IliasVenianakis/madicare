import 'package:flutter/material.dart';
import '../../core/formatters.dart';
import 'package:medicare/controller/timePicker/timePickerWidget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view/questionnair/screens_variants/select_date_medication/dateMedicationTemplate.dart';
import '../theme/themes.dart';
import 'package:medicare/bloc/doctor_form/doctor_form_cubit.dart';
import 'package:medicare/core/dates.dart';

///--------------------------------------------------------------
/// Widget to edit the date and time of a doctor's appointment.
class EditDateAndHour extends StatefulWidget {
  DateTime myDateTime; // The current selected appointment date/time

  EditDateAndHour({
    Key? key,
    required this.myDateTime,
  }) : super(key: key);

  @override
  State<EditDateAndHour> createState() => _EditDateAndHourState();
}

/// Tracks whether the expansion tile is open
bool nameExpansionTileState = false;

class _EditDateAndHourState extends State<EditDateAndHour> {
  @override
  void initState() {
    super.initState();
    nameExpansionTileState = false; // Initially collapsed
  }

  @override
  void dispose() {
    // Reset to a sentinel value when the widget is disposed
    widget.myDateTime = DateTime.utc(2099, 11, 30);
    super.dispose();
  }

  /// Returns the appropriate subtitle for the ExpansionTile
  Widget subtitleState(DateTime time) {
    // Sentinel value means no appointment set
    if (time.isAtSameMomentAs(DateTime.utc(2099, 11, 30))) {
      return const Text('There is not an appointment');
    } else {
      // Display the current appointment date and time
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('There is an appointment at: '),
          Row(
            children: [
              Text(
                  '${widget.myDateTime.month}/${widget.myDateTime.day}/${widget.myDateTime.year} '),
              Text(
                  'at ${hour12(widget.myDateTime.hour).toString().padLeft(2, '0')}:${widget.myDateTime.minute.toString().padLeft(2, '0')} ${amPm(widget.myDateTime.hour)}'),
            ],
          )
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Card(
        elevation: 5,
        child: ExpansionTile(
          // Toggle the expansion state
          onExpansionChanged: (bool expanded) {
            setState(() {
              nameExpansionTileState = expanded;
            });
          },
          title: Text(
            'Appointment with the doctor',
            style: TextStyle(
              color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: nameExpansionTileState
              ? const Text('') // Empty when expanded
              : subtitleState(widget.myDateTime), // Show appointment info when collapsed
          children: <Widget>[
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: Column(
                children: <Widget>[
                  // Date picker section
                  const Padding(
                    padding: EdgeInsets.only(top: 16.0),
                    child: Text(
                      'On what date do you have an appointment?',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  DayPicker(
                    myTime: DateTime.now(),
                    onMedicineNameChanged: (newValue) {
                      // New date, keeping the time already chosen
                      final time = isNoEndDate(widget.myDateTime)
                          ? DateTime.now()
                          : widget.myDateTime.toLocal();
                      widget.myDateTime = DateTime(newValue.year, newValue.month,
                          newValue.day, time.hour, time.minute);
                      context
                          .read<DoctorFormCubit>()
                          .setAppointment(widget.myDateTime);
                    },
                  ),

                  // Time picker section
                  const Padding(
                    padding: EdgeInsets.only(top: 16.0),
                    child: Text(
                      'On what hour do you have an appointment?',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.35,
                    child: TimePickerWidget(
                      initialTime: widget.myDateTime,
                      onTimeChange: (time) {
                        setState(() {
                          // If no appointment was previously set, initialize it
                          if (isNoEndDate(widget.myDateTime)) {
                            widget.myDateTime = DateTime.now();
                          }
                          // Combine selected date with the new time
                          widget.myDateTime = DateTime(
                            widget.myDateTime.year,
                            widget.myDateTime.month,
                            widget.myDateTime.day,
                            time.hour,
                            time.minute,
                          );

                          // Store it in the doctor form
                          context
                              .read<DoctorFormCubit>()
                              .setAppointment(widget.myDateTime);
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
