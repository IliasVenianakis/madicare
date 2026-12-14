import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../constants/constantTexts.dart'; // App-wide constants and text styles
import '../../../../controller/models/simpleNavigator.dart'; // Navigation helper
import '../../../../controller/headers/questionnairHeader.dart'; // Header widget for questionnaire screens
import '../../../../controller/theme/themes.dart'; // Theme definitions
import 'inform_when_med_reach_quantity.dart'; // Next screen
import 'numeric_input_screen_bases.dart'; // Base screen for numeric input
import 'package:medicare/bloc/medicine_form/medicine_form_cubit.dart';

// Screen for entering how many units of the medicine the user currently has
class HowMedicinIHave extends StatefulWidget {

  HowMedicinIHave({Key? key}) : super(key: key);
  static const String id = 'HowMedicinIHave'; // Unique route ID

  @override
  State<HowMedicinIHave> createState() => _HowMedicinIHaveState();
}

class _HowMedicinIHaveState extends State<HowMedicinIHave> {
  final TextEditingController _textEditingController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize the text field with the current total amount of medicine
    _updateTextField(context.read<MedicineFormCubit>().state.quantity);
  }

  void _updateTextField(int value) {
    // Display '0' if value is -1 (null-like), otherwise display the actual value
    _textEditingController.text = (value == -1 ? 0 : value).toString();
  }

  @override
  void dispose() {
    _textEditingController.dispose(); // Clean up the controller
    super.dispose();
  }

  // Save the entered value into the form
  void _saveValue() {
    String text = _textEditingController.text;

    int? parsedValue = int.tryParse(text); // Convert input to integer
    if (parsedValue != null) {
      setState(() {
        // 0 turns quantity tracking off (stored as -1)
        context.read<MedicineFormCubit>().setQuantity(parsedValue);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return NumericInputScreenBases(
      myPadding: MediaQuery.of(context).size.height * 0.3, // Top padding for layout
      myFactionalityOfButton: true, // Button is functional
      myHeaderSpace: null, // No extra header space
      myOnPress: () {
        _saveValue(); // Save the input value
        // Navigate to next screen after saving
        navigateToScreen(
            context,
                (context) => InformWhenMedicinReachOrderQuantity(
              
            ));
      },
      myTextOfTheButton: 'Next', // Button label
      textEditingController: _textEditingController, // Controller for numeric input
      details: Text(
        'Left', // Label next to the input field
        style: kTextForFifthScreen(
            textFillColor(themeProvider.themeMode == ThemeMode.dark)),
      ),
      myQuestionnairHeader: const QuestionnairHeader(
        myImagePath: 'assets/images/isThisMedicine.png', // Header image
        myText: 'How many do you have left? \n', // Header text
      ),
    );
  }
}
