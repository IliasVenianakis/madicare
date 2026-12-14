import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../controller/models/customCardDecorationQ.dart';
import '../../../controller/models/simpleNavigator.dart';
import '../../../controller/appBar/third_app_bar.dart';
import '../../../controller/buttons/buttonQ/buttonSimpleQuest.dart';
import '../../../controller/headers/questionnairHeader.dart';
import '../../../controller/theme/themes.dart';
import '../hourSelecters/multi_select_hours.dart';
import '../hourSelecters/single_hour_selecter.dart';
import '../selectOfHowManyTimeADayTheMedicationWillBe/select_of_what_day_Int.dart';

class ForthScreenQ extends StatefulWidget {

  ForthScreenQ({Key? key}) : super(key: key);
  static const String id = 'ForthScreenQ';

  @override
  State<ForthScreenQ> createState() => _ForthScreenQState();
}

class _ForthScreenQState extends State<ForthScreenQ> {
  @override
  void initState() {
    super.initState();
    context.read<MedicineFormCubit>().clearDoses(); // Clear previous time/mapping data
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    final backGroundColor = backgroundColorOfTheMedicinSearchScreens(
        themeProvider.themeMode == ThemeMode.dark); // Dynamic background

    return ForthScreenStateLess(
      
      backGroundColor: backGroundColor,
    );
  }
}

//======================================================
// Stateless implementation with the UI for selecting frequency
class ForthScreenStateLess extends StatelessWidget {
  final Color backGroundColor; // Background color

  ForthScreenStateLess({
    Key? key,
    
    required this.backGroundColor,
  }) : super(key: key);

  // Save how many doses per day; new doses start at "now" with quantity 1
  void setSelectedValue(BuildContext context, int value) {
    context.read<MedicineFormCubit>().setTimesPerDay(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backGroundColor, // Set background
      appBar: ThirdAppBar(
          colorTheme: Theme.of(context).brightness == Brightness.dark,
          medicine: context.read<MedicineFormCubit>().state.name,
          myIcon: Icons.arrow_back, // Back arrow
          onTap: () {
            Navigator.pop(context); // Go back
          },
          imageColor: logoOfTheSearchScreens(
              Theme.of(context).brightness == Brightness.dark)),
      body: Column(
        children: [
          const QuestionnairHeader(
            myImagePath: 'assets/images/calendar.png',
            myText: 'How often you will take it?', // Header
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
                        const SizedBox(height: 4),
                        // Option: Once a day
                        ButtonSimpleQuest(
                          text: '    Once a day',
                          onPressed: () {
                            setSelectedValue(context, 1); // Save selection
                            navigateToScreen(
                                context,
                                    (context) => TimeScreenQ(
                                  
                                ));
                          },
                        ),
                        // Option: Twice a day
                        ButtonSimpleQuest(
                          text: '    Twice  a day',
                          onPressed: () {
                            setSelectedValue(context, 2); // Save selection
                            navigateToScreen(
                                context,
                                    (context) => MultiSelectHours(
                                  
                                ));
                          },
                        ),
                        // Option: 3 times a day
                        ButtonSimpleQuest(
                          text: '    3 times a day',
                          onPressed: () {
                            setSelectedValue(context, 3);
                            navigateToScreen(
                                context,
                                    (context) => MultiSelectHours(
                                  
                                ));
                          },
                        ),
                        // Option: More than 3 times a day
                        ButtonSimpleQuest(
                          text: '    More than 3 times a day',
                          onPressed: () {
                            navigateToScreen(
                                context,
                                    (context) =>
                                    SelectOfHowManyOnADay());
                          },
                        ),
                        // Option: Only when needed
                        ButtonSimpleQuest(
                          text: '    Only when is needed',
                          onPressed: () {
                            openSummary(context);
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
