import 'dart:developer';

import 'package:flutter/material.dart';
import '../../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:numberpicker/numberpicker.dart'; // Number picker widget
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../constants/constantTexts.dart'; // Text styles
import '../../../../controller/buttons/bigMainButtons/bigButtonWithIcon.dart'; // Big button with icon
import '../../../../controller/models/customCardDecorationQ.dart'; // Custom decoration
import '../../../../controller/appBar/third_app_bar.dart'; // Custom AppBar
import '../../../../controller/headers/questionnairHeader.dart'; // Header widget
import '../../../../controller/theme/themes.dart'; // Theme helpers

// Generic number picker screen used for multiple questionnaire screens
class NumberPickerScreen extends StatefulWidget {
  final String title; // Screen title
  final String downText; // Text displayed below the picker
  final int minValue; // Minimum value selectable
  final int maxValue; // Maximum value selectable
  final String upText; // Text displayed above the picker
  final int whatTypeIm; // Type of value this picker sets in the form
  final VoidCallback navigator; // Function to navigate to next screen
  final String myImage; // Header image

  NumberPickerScreen({
    required this.title,
    required this.downText,
    required this.minValue,
    required this.maxValue,
    required this.upText,
    required this.whatTypeIm,
    required this.navigator,
    required this.myImage,
  });

  @override
  _NumberPickerScreenState createState() => _NumberPickerScreenState();
}

class _NumberPickerScreenState extends State<NumberPickerScreen> {
  late int _currentHorizontalIntValue; // Selected value in the picker

  @override
  void initState() {
    super.initState();
    _currentHorizontalIntValue = widget.minValue; // Initialize with min value
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    // Background color based on theme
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
          Navigator.pop(context); // Go back
        },
        imageColor:
        logoOfTheSearchScreens(themeProvider.themeMode == ThemeMode.dark),
      ),

      body: Column(
        children: [
          // Header with image and title
          QuestionnairHeader(
            myImagePath: widget.myImage,
            myText: widget.title,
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
                        const SizedBox(height: 30),

                        Column(
                          children: <Widget>[
                            // Optional text above picker
                            Text(
                              widget.upText,
                              style: kTextForScreensVerians(
                                fillColorOfTheSelectDayScreen(
                                  themeProvider.themeMode == ThemeMode.dark,
                                ),
                              ),
                            ),
                            const Padding(padding: EdgeInsets.only(top: 30)),

                            // Horizontal number picker
                            NumberPicker(
                              textStyle: const TextStyle(fontSize: 25),
                              selectedTextStyle: const TextStyle(fontSize: 35),
                              itemCount: 5, // Number of visible items
                              value: _currentHorizontalIntValue,
                              minValue: widget.minValue,
                              maxValue: widget.maxValue,
                              step: 1,
                              itemHeight: 60,
                              itemWidth: 60,
                              axis: Axis.horizontal,
                              onChanged: (value) =>
                                  setState(() => _currentHorizontalIntValue = value),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(90),
                                border: Border.all(
                                    color: fillColorOfTheSelectDayScreen(
                                        themeProvider.themeMode == ThemeMode.dark),
                                    width: 2),
                              ),
                            ),
                            const Padding(padding: EdgeInsets.only(top: 30)),

                            // Text below picker
                            Text(widget.downText,
                                style: kTextForScreensVerians(
                                    fillColorOfTheSelectDayScreen(
                                        themeProvider.themeMode ==
                                            ThemeMode.dark))),
                          ],
                        ),

                        const SizedBox(height: 220),

                        // Next button to save selection and navigate
                        BigButtonWithIcon(
                          myIcon: Icons.arrow_right,
                          onPressed: () {
                            final form = context.read<MedicineFormCubit>();

                            // Save the selected value based on picker type
                            switch (widget.whatTypeIm) {
                              case 1:
                                form.setEveryXDays(_currentHorizontalIntValue);
                                break;
                              case 2:
                                form.setEveryXWeeks(_currentHorizontalIntValue);
                                break;
                              case 3:
                                form.setEveryXMonths(_currentHorizontalIntValue);
                                break;
                              case 4:
                                form.setTimesPerDay(_currentHorizontalIntValue);
                                break;
                              default:
                                log("Unknown picker type: ${widget.whatTypeIm}");
                            }

                            // Navigate to the next screen
                            widget.navigator();
                          },
                          buttonText: 'Next',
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
