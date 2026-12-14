
import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../controller/models/customCardDecorationQ.dart'; // Custom decoration for cards
import '../../../controller/models/simpleNavigator.dart'; // Navigation helper
import '../../../controller/appBar/third_app_bar.dart'; // Custom AppBar
import '../../../controller/buttons/bigMainButtons/bigButtonWithIcon.dart'; // Big button with icon widget
import '../../../controller/theme/themes.dart'; // Theme helpers

// Screen where user can add extra comments or instructions for medicine
class PutComments extends StatefulWidget {

  const PutComments({Key? key}) : super(key: key);

  static const String id = 'PutComments'; // Unique route ID

  @override
  State<PutComments> createState() => _PutCommentsState();
}

// Global variable to store comments temporarily
String comments = ''; // Initialize with empty string

class _PutCommentsState extends State<PutComments> {
  final TextEditingController _commentsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Set initial text of the TextField with existing comments from the form
    _commentsController.text = context.read<MedicineFormCubit>().state.comments;
  }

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
            Navigator.pop(context); // Go back on back arrow
          },
          imageColor: logoOfTheSearchScreens(
              themeProvider.themeMode == ThemeMode.dark)),

      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 90.0),
              child: Container(
                height: double.infinity,
                width: double.infinity,
                decoration: getCustomBoxDecoration(
                    Theme.of(context).brightness == Brightness.dark),
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      const Padding(padding: EdgeInsets.only(top: 38)),

                      // TextField container for extra instructions
                      Container(
                        decoration:
                        BoxDecoration(borderRadius: BorderRadius.circular(20)),
                        width: MediaQuery.of(context).size.width * 0.85,
                        height: MediaQuery.of(context).size.height * 0.25,
                        child: TextField(
                          onChanged: (text) {
                            setState(() {
                              comments = text; // Update comments as user types
                            });
                          },
                          maxLines: 8,
                          decoration: InputDecoration(
                              filled: true,
                              fillColor: textFieldFillColor(
                                  themeProvider.themeMode == ThemeMode.dark),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              hintStyle: TextStyle(color: Colors.grey),
                              hintText:
                              "Would you like to add extra instractions?"),
                          controller: _commentsController,
                        ),
                      ),

                      // Spacer between TextField and button
                      Padding(
                          padding: EdgeInsets.only(
                            top: MediaQuery.of(context).size.height * 0.3,
                          )),

                      // Next button to proceed to the next questionnaire screen
                      BigButtonWithIcon(
                        buttonText: '   Settings',
                        onPressed: () {
                          context.read<MedicineFormCubit>().markInstructionsSet(); // Flag that this step is completed
                          context.read<MedicineFormCubit>().setComments(_commentsController.text); // Save comments
                          returnToSummary(context);
                        },
                        myIcon: Icons.arrow_right,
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
