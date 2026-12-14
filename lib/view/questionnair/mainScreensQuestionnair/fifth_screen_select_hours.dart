import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/constantTexts.dart';
import '../../../controller/models/customCardDecorationQ.dart';
import '../../../controller/models/simpleNavigator.dart';
import '../../../controller/appBar/third_app_bar.dart';
import '../../../controller/buttons/bigMainButtons/bigButtonWithIcon.dart';
import '../../../controller/buttons/buttonQ/CustomButtonWithIconOnTheLeft.dart';
import '../../../controller/headers/questionnairHeader.dart';
import '../../../controller/theme/themes.dart';

import '../screens_variants/select_date_medication/start_of_the_medication.dart';
import '../screens_variants/select_quantity/how_many_medicine_i_have.dart';
import '../screens_variants/when_should_we_take_meds_screen.dart';
import 'package:medicare/bloc/auth/auth_bloc.dart';
import 'package:medicare/bloc/medicines/medicines_bloc.dart';
import 'package:medicare/bloc/medicine_form/medicine_form_cubit.dart';

class FifthScreenQ extends StatefulWidget {
  const FifthScreenQ({Key? key}) : super(key: key);
  static const String id = 'FifthScreenQ';

  @override
  State<FifthScreenQ> createState() => _FifthScreenQState();
}

class _FifthScreenQState extends State<FifthScreenQ> {
  bool _saving = false;

  /// Saves the medicine through the MedicinesBloc: local file, Firestore
  /// (when online) and reminders, in one place.
  void _save() {
    if (_saving) return;
    setState(() => _saving = true);
    final owner = context.read<AuthBloc>().state.email;
    final medicine = context.read<MedicineFormCubit>().state.toMedicine(owner);
    context.read<MedicinesBloc>().add(MedicineSaved(medicine));
    context.read<MedicineFormCubit>().reset();
    navigatorToTheScreenHolder(context, 0);
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<MedicineFormCubit>().state; // rebuilds on change
    final themeProvider = context.watch<ThemeCubit>().state; // Theme provider
    final backGroundColor = backgroundColorOfTheMedicinSearchScreens(
        themeProvider.themeMode == ThemeMode.dark); // Dynamic background color

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: backGroundColor,
      appBar: ThirdAppBar(
          colorTheme: themeProvider.themeMode == ThemeMode.dark,
          medicine: '  ',
          myIcon: Icons.arrow_back,
          onTap: () {
            Navigator.pop(context); // Go back
          },
          imageColor: logoOfTheSearchScreens(
              themeProvider.themeMode == ThemeMode.dark)),
      body: Column(
        children: [
          const QuestionnairHeader(
            myImagePath: 'assets/images/alarm-clock.png',
            myText: 'Name of the medicin. ', // Header of the screen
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
                  child: Column(
                    children: <Widget>[
                      // Instruction box at the top
                      Container(
                        width: double.infinity,
                        height: 64,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(30),
                              topRight: Radius.circular(30)),
                          color: cardTextColorBackground(
                              themeProvider.themeMode == ThemeMode.dark),
                        ),
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: MediaQuery.of(context).size.width * 0.05,
                            right: MediaQuery.of(context).size.width * 0.05,
                          ),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Almost done. Would you like to:',
                                  style: kTextForScreensVerians(blackWhiteColor(
                                      themeProvider.themeMode ==
                                          ThemeMode.dark)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Button to set treatment duration
                      CustomButtonWithIconOnTheLeft(
                          myBool: form.durationSet,
                          iconColor: getLightGreyAndBlueColor(
                              themeProvider.themeMode == ThemeMode.dark),
                          color: blackWhiteColor(
                              themeProvider.themeMode == ThemeMode.dark),
                          text: "Set treatment duration?",
                          icon: Icons.calendar_month,
                          onTap: () {
                            navigateToScreen(
                                context,
                                    (context) => StartOfTheMedication(
                                  
                                ));
                          }),
                      // Button to set refill reminder
                      CustomButtonWithIconOnTheLeft(
                          myBool: form.refillSet,
                          iconColor: getLightGreyAndBlueColor(
                              themeProvider.themeMode == ThemeMode.dark),
                          color: blackWhiteColor(
                              themeProvider.themeMode == ThemeMode.dark),
                          text: "Refill reminder added",
                          icon: Icons.medication_outlined,
                          onTap: () {
                            navigateToScreen(
                                context,
                                    (context) => HowMedicinIHave(
                                  
                                ));
                            log("i m screen number 2");
                          }),
                      // Button to add extra instructions
                      CustomButtonWithIconOnTheLeft(
                          myBool: form.instructionsSet,
                          iconColor: getLightGreyAndBlueColor(
                              themeProvider.themeMode == ThemeMode.dark),
                          color: blackWhiteColor(
                              themeProvider.themeMode == ThemeMode.dark),
                          text: "Add instructions?",
                          icon: Icons.note_add_outlined,
                          onTap: () {
                            navigateToScreen(
                                context,
                                    (context) => WhenShouldWeTakeTheMeds(
                                  
                                ));
                            log("Do you want to add instructions");
                          }),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.05,
                      ),
                      // Save button at the bottom
                      BigButtonWithIcon(
                        buttonText: '   Save',
                        onPressed: _saving ? null : _save,
                        myIcon: Icons.check,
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
