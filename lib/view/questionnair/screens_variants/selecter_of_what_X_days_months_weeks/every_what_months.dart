import 'package:flutter/material.dart';

import '../../../../controller/models/simpleNavigator.dart'; // Navigation helper
import '../../mainScreensQuestionnair/forth_screen_select_days.dart'; // Next screen after selection
import 'numberPickerScreen.dart'; // Generic number picker screen

// Screen for selecting the frequency in months for medicine intake
class EveryWhatMonth extends StatelessWidget {

  const EveryWhatMonth({Key? key}) : super(key: key);
  static const String id = 'EveryWhatMonth'; // Unique route ID

  @override
  Widget build(BuildContext context) {
    return NumberPickerScreen(
      title: 'Set time period in months', // Screen title
      upText: 'Every what', // Text displayed above the picker
      downText: 'month(s)', // Text displayed below the picker
      minValue: 1, // Minimum selectable value
      maxValue: 12, // Maximum selectable value
      whatTypeIm: 3, // Tells NumberPickerScreen to save value as months
      navigator: () {
        // Navigate to the next screen after selection
        navigateToScreen(
            context,
                (context) => ForthScreenQ(
              
            ));
      },
      myImage: 'assets/images/calendar.png', // Image displayed in header
    );
  }
}
