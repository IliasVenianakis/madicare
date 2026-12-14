import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:medicare/view/questionnair/screens_variants/selecter_of_what_X_days_months_weeks/every_what_days.dart';
import 'package:medicare/view/questionnair/screens_variants/selecter_of_what_X_days_months_weeks/every_what_months.dart';
import 'package:medicare/view/questionnair/screens_variants/specific_days_of_the_weak.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../controller/models/customCardDecorationQ.dart';
import '../../../controller/models/simpleNavigator.dart';

import '../../../controller/appBar/third_app_bar.dart';
import '../../../controller/buttons/buttonQ/buttonSimpleQuest.dart';
import '../../../controller/headers/questionnairHeader.dart';
import '../../../controller/theme/themes.dart';
import 'forth_screen_select_days.dart';
import '../screens_variants/selecter_of_what_X_days_months_weeks/every_what_weeks.dart';

class ThirdScreenQ extends StatefulWidget {

  ThirdScreenQ({Key? key}) : super(key: key);

  static const String id = 'ThirdScreenQ';

  @override
  State<ThirdScreenQ> createState() => _ThirdScreenQState();
}

class _ThirdScreenQState extends State<ThirdScreenQ> {
  @override
  initState() {
    super.initState();
    context.read<MedicineFormCubit>().clearRecurrence(); // Reset times for new input
  }

  @override
  Widget build(BuildContext context) {
    return ThirdScreenQStateless(
      
    );
  }
}

class ThirdScreenQStateless extends StatelessWidget {

  ThirdScreenQStateless({Key? key}) : super(key: key);

  // Save selected frequency in the form
  void setSelectedValue(BuildContext context, String value) {
    context.read<MedicineFormCubit>().setDaysOfMedicine(value);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    final backGroundColor = backgroundColorOfTheMedicinSearchScreens(
        themeProvider.themeMode == ThemeMode.dark); // Background color based on theme

    return Scaffold(
      backgroundColor: backGroundColor,
      appBar: ThirdAppBar(
        // Show medicine name from first screen
        medicine: context.read<MedicineFormCubit>().state.name,
        myIcon: Icons.arrow_back,
        onTap: () {
          Navigator.pop(context); // Navigate back
        },
        imageColor:
        logoOfTheSearchScreens(themeProvider.themeMode == ThemeMode.dark),
        colorTheme: themeProvider.themeMode == ThemeMode.dark,
      ),
      body: Column(
        children: [
          const QuestionnairHeader(
            myImagePath: 'assets/images/calendar.png',
            myText: 'How often you will take it?', // Header
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 90.0), // Top padding
              child: Container(
                height: double.infinity,
                width: double.infinity,
                decoration: getCustomBoxDecoration(
                    Theme.of(context).brightness == Brightness.dark), // Card styling
                child: SingleChildScrollView(
                  child: Padding(
                    padding:
                    const EdgeInsets.only(top: 30.0, left: 20, right: 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 4),
                        // Each button sets frequency or navigates to more detailed selection
                        ButtonSimpleQuest(
                          text: '    Every Day',
                          onPressed: () {
                            setSelectedValue(context, 'Everyday'); // Save choice
                            navigateToScreen(
                                context,
                                    (context) => ForthScreenQ(
                                  
                                )); // Navigate to next screen
                          },
                        ),
                        ButtonSimpleQuest(
                          text: '    Every 2 Days',
                          onPressed: () {
                            setSelectedValue(context, 'EveryTwoDays');
                            navigateToScreen(
                                context,
                                    (context) => ForthScreenQ(
                                  
                                ));
                          },
                        ),
                        ButtonSimpleQuest(
                          text: '    Specific days of the week',
                          onPressed: () {
                            navigateToScreen(
                                context,
                                    (context) =>
                                    SpecificDaysOfTheWeak());
                          },
                        ),
                        ButtonSimpleQuest(
                          text: '    Every X Days',
                          onPressed: () {
                            navigateToScreen(context,
                                    (context) => EveryWhatDay());
                          },
                        ),
                        ButtonSimpleQuest(
                          text: '    Every X Weeks',
                          onPressed: () {
                            navigateToScreen(context,
                                    (context) => EveryWhatWeeks());
                          },
                        ),
                        ButtonSimpleQuest(
                          text: '    Every X Months',
                          onPressed: () {
                            navigateToScreen(context,
                                    (context) => EveryWhatMonth());
                          },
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
