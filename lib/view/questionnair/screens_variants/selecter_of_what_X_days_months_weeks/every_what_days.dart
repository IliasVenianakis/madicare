import 'package:flutter/material.dart';

import '../../../../controller/models/simpleNavigator.dart'; // Navigation helper
import '../../mainScreensQuestionnair/forth_screen_select_days.dart'; // Next screen after selection
import 'numberPickerScreen.dart'; // Generic number picker screen

// Screen for selecting the frequency in days for medicine intake
class EveryWhatDay extends StatelessWidget {

  const EveryWhatDay({Key? key}) : super(key: key);
  static const String id = 'EveryWhatDay'; // Unique route ID

  @override
  Widget build(BuildContext context) {
    return NumberPickerScreen(
      title: 'Days interval definition', // Screen title
      upText: 'Every what', // Text displayed above the picker
      downText: 'days', // Text displayed below the picker
      minValue: 2, // Minimum selectable value
      maxValue: 60, // Maximum selectable value
      whatTypeIm: 1, // Tells NumberPickerScreen to save value as days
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
