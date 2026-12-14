
import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../controller/models/customCardDecorationQ.dart'; // Custom card decoration
import '../../../controller/models/simpleNavigator.dart'; // Navigation helper
import '../../../controller/appBar/third_app_bar.dart'; // Custom AppBar
import '../../../controller/buttons/buttonQ/buttonSimpleQuest.dart'; // Simple question button
import '../../../controller/headers/questionnairHeader.dart'; // Header widget
import '../../../controller/theme/themes.dart'; // Theme helpers
import 'select_date_medication/expiration_date_of_medication.dart'; // Custom expiration date picker
import 'select_quantity/selecter_of_how_many_days.dart'; // Number-of-days picker

// Screen to select the duration of medicine intake
class DurationOfMed extends StatefulWidget {

  const DurationOfMed({Key? key}) : super(key: key);
  static const String id = 'DurationOfMed'; // Unique route ID

  @override
  State<DurationOfMed> createState() => _DurationOfMedState();
}

class _DurationOfMedState extends State<DurationOfMed> {
  int selectedValue = 0; // Value for custom number-of-days input
  int daysValue = 0; // Temporary variable for days
  DateTime? newDate; // Stores calculated ending date

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    // Set background color based on theme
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
          // Header with question text and image
          const QuestionnairHeader(
            myImagePath: 'assets/images/calendar.png',
            myText: 'How often you will take it?',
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
                      children: [
                        // Predefined durations
                        ButtonSimpleQuest(
                          text: '    Receiving for 5 days',
                          onPressed: () {
                            newDate = context.read<MedicineFormCubit>().state.startDate
                                .add(const Duration(days: 5));
                            context.read<MedicineFormCubit>().setEndDate(newDate!);
                            returnToSummary(context);
                          },
                        ),
                        ButtonSimpleQuest(
                          text: '    Receiving for 7 day',
                          onPressed: () {
                            newDate = context.read<MedicineFormCubit>().state.startDate
                                .add(const Duration(days: 7));
                            context.read<MedicineFormCubit>().setEndDate(newDate!);
                            returnToSummary(context);
                          },
                        ),
                        ButtonSimpleQuest(
                          text: '    Receiving for 10 day',
                          onPressed: () {
                            newDate = context.read<MedicineFormCubit>().state.startDate
                                .add(const Duration(days: 10));
                            context.read<MedicineFormCubit>().setEndDate(newDate!);
                            returnToSummary(context);
                          },
                        ),
                        ButtonSimpleQuest(
                          text: '    Receiving for 30 day',
                          onPressed: () {
                            newDate = context.read<MedicineFormCubit>().state.startDate
                                .add(const Duration(days: 30));
                            context.read<MedicineFormCubit>().setEndDate(newDate!);
                            returnToSummary(context);
                          },
                        ),

                        // Custom number-of-days selection
                        ButtonSimpleQuest(
                          text: '    Number of days',
                          onPressed: () async {
                            final result = await Navigator.push<int?>(
                              context,
                              NoAnimationMaterialPageRoute(
                                builder: (context) =>
                                    SelecterOfHowManyDaysMedication(
                                      onValueSaved: selectedValue,
                                    ),
                              ),
                            );
                            if (result != null) {
                              newDate = context.read<MedicineFormCubit>().state.startDate
                                  .add(Duration(days: result));
                              context.read<MedicineFormCubit>().setEndDate(newDate!);
                              returnToSummary(context);
                            }
                          },
                        ),

                        // Custom expiration date selection
                        ButtonSimpleQuest(
                          text: '    Set expiration date',
                          onPressed: () async {
                            newDate = await Navigator.push(
                              context,
                              NoAnimationMaterialPageRoute(
                                builder: (context) =>
                                    ExpirationDateOfMedication(
                                      
                                    ),
                              ),
                            );
                          },
                        ),

                        // Ongoing treatment option
                        ButtonSimpleQuest(
                          text: '    Ongoing treatment',
                          onPressed: () {
                            newDate = DateTime.utc(2100, 0, 0); // Arbitrary far future date
                            context.read<MedicineFormCubit>().setEndDate(newDate!);
                            returnToSummary(context);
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

// MaterialPageRoute without animation for smooth transitions
class NoAnimationMaterialPageRoute<T> extends MaterialPageRoute<T> {
  NoAnimationMaterialPageRoute({
    required WidgetBuilder builder,
    RouteSettings? settings,
  }) : super(builder: builder, settings: settings);

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Duration get reverseTransitionDuration => Duration.zero;
}
