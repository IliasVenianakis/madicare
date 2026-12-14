import 'package:flutter/material.dart';

import '../../../controller/models/simpleNavigator.dart'; // Custom navigator helper
import '../hourSelecters/multi_select_hours.dart'; // Next screen after selecting number of doses
import '../screens_variants/selecter_of_what_X_days_months_weeks/numberPickerScreen.dart'; // Generic number picker widget

// Screen to select how many times a medicine should be taken per day
class SelectOfHowManyOnADay extends StatelessWidget {

  const SelectOfHowManyOnADay({Key? key})
      : super(key: key);

  // Unique route ID for navigation
  static const String id = 'SelectOfHowManyOnADay';

  @override
  Widget build(BuildContext context) {
    return NumberPickerScreen(
      myImage: 'assets/images/alarm-clock.png', // Display image at top of screen
      title: 'Set how many times in a day', // Screen title
      upText: '', // Text shown above the number picker (empty here)
      downText: 'times in a day', // Text shown below the number picker
      minValue: 4, // Minimum selectable times
      maxValue: 24, // Maximum selectable times
      whatTypeIm: 4, // Identifier to distinguish type of number selection
      navigator: () {
        // Action when number selection is confirmed: navigate to MultiSelectHours screen
        navigateToScreen(
            context,
                (context) => MultiSelectHours(
              
            ));
      },
    );
  }
}
