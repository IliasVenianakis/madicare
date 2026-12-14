import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:medicare/view/questionnair/mainScreensQuestionnair/third_screen_How_Often.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../controller/models/customCardDecorationQ.dart';
import '../../../controller/models/simpleNavigator.dart';

import '../../../controller/appBar/third_app_bar.dart';
import '../../../controller/buttons/buttonQ/buttonSimpleQuestWithIcon.dart';
import '../../../controller/headers/questionnairHeader.dart';
import '../../../controller/theme/themes.dart';

class SecondScreenQ extends StatelessWidget {
  const SecondScreenQ({Key? key}) : super(key: key);
  static const String id = 'SecondScreenQ';

  // Save selected medicine type and image in the form cubit
  void setSelectedValue(BuildContext context, String value, String myImage) {
    context.read<MedicineFormCubit>().setType(value, myImage);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    final backGroundColor = backgroundColorOfTheMedicinSearchScreens(
        themeProvider.themeMode == ThemeMode.dark); // Dynamic background

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: backGroundColor,
      appBar: ThirdAppBar(
          medicine: context.read<MedicineFormCubit>().state.name, // Show medicine name
          colorTheme: themeProvider.themeMode == ThemeMode.dark,
          myIcon: Icons.arrow_back, // Back button
          onTap: () {
            Navigator.pop(context); // Navigate back
          },
          imageColor: logoOfTheSearchScreens(
              themeProvider.themeMode == ThemeMode.dark)),
      body: Column(
        children: [
          const QuestionnairHeader(
            myImagePath: 'assets/images/capsules.jpg',
            myText: 'What type the medicine is?', // Header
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
                        // Each option button saves type and image, then navigates
                        ButtonSimpleQuestWithIcon(
                            myImagePath: 'assets/images/choises/pill.png',
                            text: '    Pill',
                            onPressed: () {
                              setSelectedValue(context,
                                  'Pill', 'assets/images/choises/pill.png');
                              navigateToScreen(
                                  context,
                                      (context) => ThirdScreenQ(
                                    
                                  ));
                            }),
                        ButtonSimpleQuestWithIcon(
                          myImagePath: 'assets/images/choises/injection.png',
                          text: '    Injection',
                          onPressed: () {
                            setSelectedValue(context, 'Injection',
                                'assets/images/choises/injection.png');
                            navigateToScreen(context,
                                    (context) => ThirdScreenQ());
                          },
                        ),
                        ButtonSimpleQuestWithIcon(
                          myImagePath: 'assets/images/choises/liquid-drug.png',
                          text: '    Solution (liquid)',
                          onPressed: () {
                            setSelectedValue(context, 'Solution (liquid)',
                                'assets/images/choises/liquid-drug.png');
                            navigateToScreen(context,
                                    (context) => ThirdScreenQ());
                          },
                        ),
                        ButtonSimpleQuestWithIcon(
                          myImagePath: 'assets/images/choises/drops.png',
                          text: '    Drops',
                          onPressed: () {
                            setSelectedValue(context,
                                'Drops', 'assets/images/choises/drops.png');
                            navigateToScreen(context,
                                    (context) => ThirdScreenQ());
                          },
                        ),
                        ButtonSimpleQuestWithIcon(
                          myImagePath: 'assets/images/choises/inhaler.png',
                          text: '    Inhaler',
                          onPressed: () {
                            setSelectedValue(context,
                                'Inhaler', 'assets/images/choises/inhaler.png');
                            navigateToScreen(context,
                                    (context) => ThirdScreenQ());
                          },
                        ),
                        ButtonSimpleQuestWithIcon(
                          myImagePath: 'assets/images/choises/dust.png',
                          text: '    Powder',
                          onPressed: () {
                            setSelectedValue(context,
                                'Powder', 'assets/images/choises/dust.png');
                            navigateToScreen(context,
                                    (context) => ThirdScreenQ());
                          },
                        ),
                        ButtonSimpleQuestWithIcon(
                          myImagePath: 'assets/images/choises/other.png',
                          text: '    Other',
                          onPressed: () {
                            setSelectedValue(context,
                                'Other', 'assets/images/choises/other.png');
                            navigateToScreen(context,
                                    (context) => ThirdScreenQ());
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
