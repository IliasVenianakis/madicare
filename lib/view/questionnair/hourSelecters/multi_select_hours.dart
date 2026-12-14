import 'dart:developer';
import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import '../../../core/formatters.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../controller/models/customCardDecorationQ.dart';
import '../../../controller/models/simpleNavigator.dart';
import '../../../controller/appBar/third_app_bar.dart';
import '../../../controller/buttons/bigMainButtons/bigButtonWithIcon.dart';
import '../../../controller/headers/questionnairHeader.dart';
import '../../../controller/theme/themes.dart';
import 'hour_and_medicine_selecter.dart';

class MultiSelectHours extends StatefulWidget {

  const MultiSelectHours({Key? key}) : super(key: key);
  static const String id = 'MultiSelectHours';

  @override
  State<MultiSelectHours> createState() => _MultiSelectHoursState();
}

class _MultiSelectHoursState extends State<MultiSelectHours> {
  DateTime now = DateTime.now(); // Current time
  String selectedValue = ''; // Currently selected value (not used here yet)
  int timeFirstHalf = 00; // Hour portion for display
  int timeSecondHalf = 00; // Minute portion for display
  String timePmAm = "PM"; // AM/PM indicator

  void setSelectedValue(String value) {
    setState(() {
      selectedValue = value;
      log(value); // Log the selected value
    });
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
        medicine: '  ', // Placeholder, shows nothing in title
        myIcon: Icons.arrow_back,
        onTap: () {
          Navigator.pop(context); // Go back
        },
        imageColor:
        logoOfTheSearchScreens(themeProvider.themeMode == ThemeMode.dark),
      ),
      body: Column(
        children: [
          QuestionnairHeader(
            myImagePath: 'assets/images/alarm-clock.png',
            myText: context.read<MedicineFormCubit>().state.name, // Display medicine name
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 90.0),
              child: Container(
                width: double.infinity,
                decoration: getCustomBoxDecoration(
                    Theme.of(context).brightness == Brightness.dark), // Card decoration
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: <Widget>[
                            const SizedBox(height: 10),
                            // Loop through each time the medicine is taken
                            for (int i = 0;
                            i <
context.read<MedicineFormCubit>().state.timesPerDay; // Number of doses
                            i++)
                              HourAndMedicinSelecter(
                                timeFirstHalf:
                                hour12(now.hour), // Hour
                                timeSecondHalf: now.minute, // Minute
                                timePmAm: amPm(now.hour), // AM/PM
                                myPointer: i, // Index for mapping
                              ),
                            SizedBox(
                                height:
                                MediaQuery.of(context).size.height * 0.2), // Bottom spacing
                          ],
                        ),
                      ),
                    ),
                    BigButtonWithIcon(
                      buttonText: '   Next', // Next button text
                      onPressed: () {
                        openSummary(context);
                      },
                      myIcon: Icons.check,
                    ),
                    SizedBox(
                        height: MediaQuery.of(context).size.height *
                            0.09), // Extra spacing for button
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
