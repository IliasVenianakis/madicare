
import 'package:flutter/material.dart';
import '../../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:medicare/controller/buttons/bigMainButtons/bigButtonWithIcon.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_holo_date_picker/flutter_holo_date_picker.dart';

import '../../../../controller/models/customCardDecorationQ.dart';
import '../../../../controller/theme/themes.dart';
import '../../../../controller/appBar/third_app_bar.dart';
import '../../../../controller/headers/questionnairHeader.dart';

// Main template for selecting a date related to medication (e.g., start or expiration date)
class DateMedicationTemplate extends StatelessWidget {
  DateMedicationTemplate({
    Key? key,
    required this.headerText,          // Text to display in the header
    required this.onPressedButtonText, // Text for the bottom button
    required this.onPressed,           // Function when button is pressed
    required this.myTime,              // Initial selected date
    required this.onMedicineNameChanged, // Callback when the date changes
  }) : super(key: key);

  Function(DateTime) onMedicineNameChanged; // Callback function to notify parent of date change
  final String headerText;
  final String onPressedButtonText;
  final VoidCallback onPressed;
  DateTime myTime; // The currently selected date

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state; // Listen to theme changes
    final backGroundColor = backgroundColorOfTheMedicinSearchScreens(
        themeProvider.themeMode == ThemeMode.dark); // Determine background color

    return Scaffold(
      resizeToAvoidBottomInset: false, // Avoid resize when keyboard appears
      backgroundColor: backGroundColor,
      appBar: ThirdAppBar(
        colorTheme: themeProvider.themeMode == ThemeMode.dark,
        medicine: context.read<MedicineFormCubit>().state.name, // Show current medicine
        myIcon: Icons.arrow_back,
        onTap: () {
          Navigator.pop(context); // Back button behavior
        },
        imageColor:
        logoOfTheSearchScreens(themeProvider.themeMode == ThemeMode.dark),
      ),
      body: Column(
        children: [
          QuestionnairHeader(
            myImagePath: 'assets/images/calendar.png', // Header image
            myText: headerText, // Header text
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 90.0),
              child: Container(
                height: double.infinity,
                width: double.infinity,
                decoration: getCustomBoxDecoration(
                    Theme.of(context).brightness == Brightness.dark), // Card decoration
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      if (headerText == 'Definition of start date')
                        Container(
                          width: double.infinity,
                          height: 64,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(30),
                                topRight: Radius.circular(30)),
                            color: cardTextColorBackground(
                                themeProvider.themeMode == ThemeMode.dark),
                          ),
                        ),
                      const SizedBox(
                        height: 20,
                      ),
                      DayPicker(
                          myTime: myTime, // Current selected date
                          onMedicineNameChanged: onMedicineNameChanged // Callback when date changes
                      ),
                      const SizedBox(
                        height: 90,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 100.0),
                        child: BigButtonWithIcon(
                          buttonText: onPressedButtonText, // Text of bottom button
                          onPressed: onPressed, // Triggered when pressed
                          myIcon: Icons.arrow_right,
                        ),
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

// Day picker widget using flutter_holo_date_picker
class DayPicker extends StatefulWidget {
  DateTime myTime; // Current selected date
  Function(DateTime) onMedicineNameChanged; // Callback for date change

  DayPicker({
    required this.myTime,
    required this.onMedicineNameChanged,
    Key? key,
  });

  @override
  State<DayPicker> createState() => _DayPickerState();
}

class _DayPickerState extends State<DayPicker> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 45),
      child: DatePickerWidget(
        looping: false, // Disable looping of dates
        firstDate: widget.myTime, // Minimum selectable date
        dateFormat: "dd/MMMM/yyyy", // Display format
        onChange: (DateTime newDate, _) {
          setState(() {
            widget.myTime = newDate; // Update current date
            widget.onMedicineNameChanged(newDate); // Notify parent of change
          });
        },
        pickerTheme: const DateTimePickerTheme(
          pickerHeight: 155,
          backgroundColor: Colors.transparent,
          itemTextStyle: TextStyle(color: Colors.black, fontSize: 20),
          dividerColor: Colors.black,
        ),
      ),
    );
  }
}
