
import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../controller/models/customCardDecorationQ.dart'; // Custom card decoration for questionnaire screens
import '../../../controller/models/simpleNavigator.dart'; // Helper function for navigation
import '../../../controller/appBar/third_app_bar.dart'; // Custom AppBar for this screen
import '../../../controller/buttons/buttonQ/buttonSimpleQuest.dart'; // Custom button widget for questions
import '../../../controller/headers/questionnairHeader.dart'; // Header widget for questionnaire screens
import '../../../controller/theme/themes.dart'; // Theme-related helpers
import 'put_comments.dart'; // Next screen for adding comments

// Screen for asking when the user should take the medicine
class WhenShouldWeTakeTheMeds extends StatelessWidget {

  WhenShouldWeTakeTheMeds({Key? key}) : super(key: key);

  static const String id = 'WhenShouldWeTakeTheMeds'; // Unique route ID

  String selectedValue = ''; // Stores the selected option

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    // Set background color based on current theme
    final backGroundColor = backgroundColorOfTheMedicinSearchScreens(
        themeProvider.themeMode == ThemeMode.dark);

    return Scaffold(
      resizeToAvoidBottomInset: false, // Prevent resize when keyboard opens
      backgroundColor: backGroundColor,

      // Custom AppBar with medicine name and back button
      appBar: ThirdAppBar(
          colorTheme: themeProvider.themeMode == ThemeMode.dark,
          medicine: context.read<MedicineFormCubit>().state.name,
          myIcon: Icons.arrow_back,
          onTap: () {
            Navigator.pop(context); // Go back when back arrow is tapped
          },
          imageColor: logoOfTheSearchScreens(
              themeProvider.themeMode == ThemeMode.dark)),

      body: Column(
        children: [
          // Header with image and question text
          const QuestionnairHeader(
            myImagePath: 'assets/images/files.png',
            myText: 'When should you take the medicine?',
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 90.0),
              child: Container(
                height: double.infinity,
                width: double.infinity,
                decoration: getCustomBoxDecoration(
                    Theme.of(context).brightness == Brightness.dark),
                child: SingleChildScrollView(
                  child: Padding(
                    padding:
                    const EdgeInsets.only(top: 30.0, left: 20, right: 20),
                    child: Column(
                      children: <Widget>[
                        const SizedBox(height: 4),

                        // Button: Before food
                        ButtonSimpleQuest(
                            text: '    Before food',
                            onPressed: () {
context.read<MedicineFormCubit>().setFoodInstructions(
                                  'Before food'); // Save selection
                              navigateToScreen(
                                  context,
                                      (context) => PutComments(
                                    
                                  ));
                            }),

                        // Button: While eating
                        ButtonSimpleQuest(
                            text: '    While eating',
                            onPressed: () {
context.read<MedicineFormCubit>().setFoodInstructions(
                                  'While eating'); // Save selection
                              navigateToScreen(context,
                                      (context) => PutComments());
                            }),

                        // Button: After food
                        ButtonSimpleQuest(
                            text: '    After food',
                            onPressed: () {
context.read<MedicineFormCubit>().setFoodInstructions(
                                  'After food'); // Save selection
                              navigateToScreen(
                                  context,
                                      (context) => PutComments(
                                    
                                  ));
                            }),

                        // Button: It doesn't matter
                        ButtonSimpleQuest(
                            text: '    It doesn\'t',
                            onPressed: () {
context.read<MedicineFormCubit>().setFoodInstructions(
                                  ''); // Save empty selection
                              navigateToScreen(
                                  context,
                                      (context) => PutComments(
                                    
                                  ));
                            }),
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
