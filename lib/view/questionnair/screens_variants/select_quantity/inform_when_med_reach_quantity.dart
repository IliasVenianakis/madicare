import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../constants/constantTexts.dart'; // App-wide constants and text styles
import '../../../../controller/models/simpleNavigator.dart'; // Navigation helper
import '../../../../controller/headers/questionnairHeader.dart'; // Header widget for questionnaire screens
import '../../../../controller/theme/themes.dart'; // Theme definitions
import 'numeric_input_screen_bases.dart'; // Base screen for numeric input
import 'package:medicare/bloc/medicine_form/medicine_form_cubit.dart';

// Screen for setting a reminder when medicine quantity reaches a certain threshold
class InformWhenMedicinReachOrderQuantity extends StatefulWidget {

  InformWhenMedicinReachOrderQuantity({Key? key})
      : super(key: key);
  static const String id = 'InformWhenMedicinReachOrderQuantity'; // Unique route ID

  @override
  State<InformWhenMedicinReachOrderQuantity> createState() =>
      _InformWhenMedicinReachOrderQuantityState();
}

class _InformWhenMedicinReachOrderQuantityState
    extends State<InformWhenMedicinReachOrderQuantity> {
  final TextEditingController _textEditingController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Retrieve the current total medicine quantity
    int myInitMedicine = context.read<MedicineFormCubit>().state.quantity;

    // Apply adjustments for the reminder threshold based on current quantity
    if (myInitMedicine != -1) {
      if (myInitMedicine >= 11) {
        myInitMedicine = myInitMedicine ~/ 2; // Half if 11 or more
      } else if (myInitMedicine >= 7 && myInitMedicine <= 10) {
        myInitMedicine -= 3; // Subtract 3 if between 7-10
      } else if (myInitMedicine >= 4 && myInitMedicine <= 6) {
        myInitMedicine -= 2; // Subtract 2 if between 4-6
      } else if (myInitMedicine >= 2 && myInitMedicine <= 3) {
        myInitMedicine -= 1; // Subtract 1 if 2-3
      } else if (myInitMedicine == 1) {
        myInitMedicine = 0; // Set to 0 if 1
      }
    } else {
      // If value is -1 (null-like), default display to 0
      myInitMedicine = 0;
    }

    // Set the adjusted or default value in the TextField
    _textEditingController.text = myInitMedicine.toString();
  }

  // Save the user input into the form
  void _saveValue() {
    String text = _textEditingController.text;

    int? parsedValue = int.tryParse(text); // Convert input to integer
    if (parsedValue != null) {
      setState(() {
        // Saves the threshold and ticks "refill reminder" on the summary
        context.read<MedicineFormCubit>().setRefillThreshold(parsedValue);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return NumericInputScreenBases(
      myPadding: MediaQuery.of(context).size.height * 0.155, // Top padding for layout
      myFactionalityOfButton: true, // Button is functional
      myHeaderSpace: const CommonDoseDescriptionContainer(
        myString: 'Remind me when I have:', // Instruction for user
      ),
      myOnPress: () {
        _saveValue(); // Save entered value
        // Navigate to the next screen
        returnToSummary(context);
      },
      myTextOfTheButton: 'Next', // Button label
      textEditingController: _textEditingController, // Controller for numeric input
      details: Text(
        'Left', // Label next to input field
        style: kTextForFifthScreen(
            textFillColor(themeProvider.themeMode == ThemeMode.dark)),
      ),
      myQuestionnairHeader: const QuestionnairHeader(
        myImagePath: 'assets/images/isThisMedicine.png', // Header image
        myText: 'When should we remind you to refill your prescription?', // Header text
      ),
    );
  }
}
