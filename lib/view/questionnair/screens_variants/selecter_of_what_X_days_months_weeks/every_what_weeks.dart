import 'package:flutter/material.dart';

import '../../../../controller/models/simpleNavigator.dart'; // Navigation helper
import '../../mainScreensQuestionnair/forth_screen_select_days.dart'; // Next screen after selection
import 'numberPickerScreen.dart'; // Generic number picker screen

// Screen for selecting the frequency in weeks for medicine intake
class EveryWhatWeeks extends StatelessWidget {

  const EveryWhatWeeks({Key? key}) : super(key: key);
  static const String id = 'EveryWhatWeeks'; // Unique route ID

  @override
  Widget build(BuildContext context) {
    return NumberPickerScreen(
      title: 'Set time period in weeks', // Screen title
      upText: 'Every what', // Text displayed above the picker
      downText: 'week(s)', // Text displayed below the picker
      minValue: 1, // Minimum selectable value
      maxValue: 10, // Maximum selectable value
      whatTypeIm: 2, // Tells NumberPickerScreen to save value as weeks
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
