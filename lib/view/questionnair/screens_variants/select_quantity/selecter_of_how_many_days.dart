import 'package:flutter/material.dart';
import '../../../../controller/headers/questionnairHeader.dart';
import 'numeric_input_screen_bases.dart';

class SelecterOfHowManyDaysMedication extends StatefulWidget {
  int onValueSaved; // Not actually used in current logic
  SelecterOfHowManyDaysMedication({Key? key, required this.onValueSaved})
      : super(key: key);
  static const String id = 'SelecterOfHowManyDaysMedication';

  @override
  State<SelecterOfHowManyDaysMedication> createState() =>
      _SelecterOfHowManyDaysMedicationState();
}

class _SelecterOfHowManyDaysMedicationState
    extends State<SelecterOfHowManyDaysMedication> {
  final TextEditingController _textEditingController = TextEditingController(); // Controller for the numeric input

  @override
  Widget build(BuildContext context) {
    return NumericInputScreenBases(
      myPadding: 175, // Space before the button at the bottom
      myQuestionnairHeader: const QuestionnairHeader(
        myImagePath: 'assets/images/quantity.png', // Header image
        myText: 'Ηow much medicine is taken each time?', // Header text
      ),
      myOnPress: () {
        // When the user presses the 'Setting' button
        String enteredText = _textEditingController.text; // Get input from text field
        int parsedValue = int.tryParse(enteredText) ?? 0; // Parse it to int, default to 0 if invalid

        Navigator.pop(context, parsedValue); // Return the entered value to previous screen
      },
      myHeaderSpace: CommonDoseDescriptionContainer(
        myString: 'Number of days definition (from the start date)', // Subheader / explanation
      ),
      textEditingController: _textEditingController, // Bind the controller
      myTextOfTheButton: 'Setting', // Button text
      details: Container(
        alignment: Alignment.center,
        width: 90,
        height: 25,
        child: const Text('Day(s)'), // Label next to numeric input
      ),
      myFactionalityOfButton: true, // Enable button functionality
    );
  }
}
