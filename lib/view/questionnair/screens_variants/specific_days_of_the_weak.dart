import 'dart:developer';

import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../controller/models/simpleNavigator.dart'; // Helper function for navigation
import '../../../controller/buttons/bigMainButtons/bigButtonWithIcon.dart'; // Big button with icon widget
import '../../../controller/models/customCardDecorationQ.dart'; // Custom decoration for cards
import '../../../controller/appBar/third_app_bar.dart'; // Custom AppBar
import '../../../controller/buttons/buttonQ/SelectedButton.dart'; // Custom selectable button
import '../../../controller/headers/questionnairHeader.dart'; // Header widget for questionnaire screens
import '../../../controller/theme/themes.dart'; // Theme helpers
import '../mainScreensQuestionnair/forth_screen_select_days.dart'; // Next screen in flow

// Screen to select specific days of the week for taking the medicine
class SpecificDaysOfTheWeak extends StatefulWidget {

  const SpecificDaysOfTheWeak({Key? key})
      : super(key: key);

  static const String id = 'SpecificDaysOfTheWeak'; // Unique route ID

  @override
  State<SpecificDaysOfTheWeak> createState() => _SpecificDaysOfTheWeakState();
}

class _SpecificDaysOfTheWeakState extends State<SpecificDaysOfTheWeak> {
  Set<int> selectedValues = {}; // Store selected weekdays as numbers 1-7

  // Toggle a weekday selection
  void toggleSelectedValue(int value) {
    setState(() {
      if (selectedValues.contains(value)) {
        selectedValues.remove(value); // Remove if already selected
      } else {
        selectedValues.add(value); // Add if not selected
      }
      log(selectedValues.toString()); // Debug: print selected days
    });
  }

  // Check if a weekday is selected
  bool isSelected(int value) {
    return selectedValues.contains(value);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    // Set background color based on current theme
    final backGroundColor = backgroundColorOfTheMedicinSearchScreens(
        themeProvider.themeMode == ThemeMode.dark);

    return Scaffold(
      backgroundColor: backGroundColor,
      // Custom AppBar with medicine name and back button
      appBar: ThirdAppBar(
        colorTheme: themeProvider.themeMode == ThemeMode.dark,
        medicine: context.read<MedicineFormCubit>().state.name,
        myIcon: Icons.arrow_back,
        onTap: () {
          Navigator.pop(context); // Go back when back arrow is tapped
        },
        imageColor:
        logoOfTheSearchScreens(themeProvider.themeMode == ThemeMode.dark),
      ),
      body: Column(
        children: [
          // Header with image and question text
          const QuestionnairHeader(
            myImagePath: 'assets/images/calendar.png',
            myText: 'What day(s) you should take your medicine',
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 30.0),
              child: Container(
                height: double.infinity,
                width: double.infinity,
                decoration: getCustomBoxDecoration(
                    Theme.of(context).brightness == Brightness.dark),
                child: SingleChildScrollView(
                  child: Padding(
                    padding:
                    const EdgeInsets.only(top: 10.0, left: 20, right: 20),
                    child: Column(
                      children: [
                        // Weekday selectors
                        WeekDaysPicker(
                            text: 'Monday',
                            onPressed: () {
                              toggleSelectedValue(1);
                            },
                            check: isSelected(1)),
                        WeekDaysPicker(
                            text: 'Tuesday',
                            onPressed: () {
                              toggleSelectedValue(2);
                            },
                            check: isSelected(2)),
                        WeekDaysPicker(
                            text: 'Wednesday',
                            onPressed: () {
                              toggleSelectedValue(3);
                            },
                            check: isSelected(3)),
                        WeekDaysPicker(
                            text: 'Thursday',
                            onPressed: () {
                              toggleSelectedValue(4);
                            },
                            check: isSelected(4)),
                        WeekDaysPicker(
                            text: 'Friday',
                            onPressed: () {
                              toggleSelectedValue(5);
                            },
                            check: isSelected(5)),
                        WeekDaysPicker(
                            text: 'Saturday',
                            onPressed: () {
                              toggleSelectedValue(6);
                            },
                            check: isSelected(6)),
                        WeekDaysPicker(
                            text: 'Sunday',
                            onPressed: () {
                              toggleSelectedValue(7);
                            },
                            check: isSelected(7)),

                        SizedBox(
                          height: MediaQuery.of(context).size.width * 0.07,
                        ),

                        // Next button, enabled only if at least one day is selected
                        BigButtonWithIcon(
                          buttonText: 'Next',
                          myIcon: Icons.arrow_right,
                          onPressed: selectedValues.isEmpty
                              ? null // Disabled if nothing selected
                              : () {
context.read<MedicineFormCubit>().setWeekdays(selectedValues); // Save selected days
                            navigateToScreen(
                              context,
                                  (context) => ForthScreenQ(
                                
                              ),
                            );
                          },
                        ),
                      ],
                    ),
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

// Reusable button widget for weekdays
class WeekDaysPicker extends StatelessWidget {
  const WeekDaysPicker({
    super.key,
    required this.text,
    required this.onPressed,
    required this.check,
  });

  final String text; // Day name
  final VoidCallback onPressed; // Toggle function
  final bool check; // Whether this day is selected

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: SelectedButton(
        text: text,
        check: check,
        onPressed: onPressed,
      ),
    );
  }
}
