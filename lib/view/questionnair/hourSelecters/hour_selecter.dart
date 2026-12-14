import 'dart:developer';

import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:medicare/controller/buttons/bigMainButtons/bigButtonWithIcon.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../controller/models/customCardDecorationQ.dart';
import '../../../controller/appBar/third_app_bar.dart';
import '../../../controller/theme/themes.dart';
import '../../../controller/specialScreensVariants/editQuantityOfMedicin.dart';
import '../../../controller/headers/questionnairHeader.dart';
import '../../../controller/timePicker/timePickerWidget.dart';

class HourSelecter extends StatefulWidget {
  final VoidCallback navigator; // Function to navigate to next screen
  final int myPointer; // Index for mapping this specific reminder

  HourSelecter({super.key, required this.navigator, required this.myPointer});

  @override
  State<HourSelecter> createState() => _HourSelecterState();
}

class _HourSelecterState extends State<HourSelecter> {
  // Time shown in the picker: the one already chosen for this dose, or now.
  late DateTime _dateTime;

  @override
  void initState() {
    super.initState();
    _dateTime =
        context.read<MedicineFormCubit>().state.reminderTime(widget.myPointer) ??
            DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;
    final backGroundColor = backgroundColorOfTheMedicinSearchScreens(
        themeProvider.themeMode == ThemeMode.dark); // Theme-aware background

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: backGroundColor,
      appBar: ThirdAppBar(
          colorTheme: themeProvider.themeMode == ThemeMode.dark,
          medicine: context.read<MedicineFormCubit>().state.name, // Show medicine name
          myIcon: Icons.arrow_back,
          onTap: () {
            Navigator.pop(context); // Back button
          },
          imageColor: logoOfTheSearchScreens(
              themeProvider.themeMode == ThemeMode.dark)),
      body: Column(
        children: [
          const QuestionnairHeader(
            myImagePath: 'assets/images/alarm-clock.png',
            myText: 'Reminder time?', // Header text
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 90.0),
              child: Container(
                height: double.infinity,
                width: double.infinity,
                decoration: getCustomBoxDecoration(
                    Theme.of(context).brightness == Brightness.dark), // Card styling
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: double.infinity,
                        height: MediaQuery.of(context).size.height * 0.09, // Header height
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(30),
                            topRight: Radius.circular(30),
                          ),
                          color: cardTextColorBackground(
                              themeProvider.themeMode == ThemeMode.dark),
                        ),
                        child: EditQuantityWidget(
                          myPointer: widget.myPointer, // Set quantity for this reminder
                        ),
                      ),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.05, // Spacing
                      ),
                      TimePickerWidget(
                        initialTime: _dateTime, // Set initial time
                        onTimeChange: (time) {
                          log(time.toString()); // Log selected time
                          setState(() {
                            _dateTime = time; // Update local time
                          });
                        },
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            top: MediaQuery.of(context).size.height * 0.1),
                        child: BigButtonWithIcon(
                            buttonText: '   Next', // Next button
                            onPressed: () {
                              // Save selected time to the form
context.read<MedicineFormCubit>().setReminderTime(widget.myPointer, _dateTime);
                              widget.navigator(); // Navigate to next screen
                            },
                            myIcon: Icons.arrow_right),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
