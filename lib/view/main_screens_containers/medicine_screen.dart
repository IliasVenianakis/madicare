import 'package:flutter/material.dart';
import 'package:medicare/constants/constantTexts.dart';
import 'package:medicare/controller/buttons/bigMainButtons/bigMainButton.dart';
import 'package:medicare/controller/models/mainCircularImage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../controller/models/simpleNavigator.dart';
import '../../controller/theme/themes.dart';
import '../helperScreensOfTheMain/medicine_view_Screen.dart';
import '../questionnair/mainScreensQuestionnair/first_screen_search.dart';
import 'package:medicare/bloc/medicines/medicines_bloc.dart';

// Main screen displaying list of medicines and option to add new medicine
class MedicineScreen extends StatelessWidget {
  const MedicineScreen({Key? key}) : super(key: key);
  static const String id = 'MedicineScreen';

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return BlocBuilder<MedicinesBloc, MedicinesState>(
        builder: (context, state) {
          if (state.status == MedicinesStatus.failure) {
            return Text(state.error ?? 'Could not read the medicines');
          }
          if (state.status != MedicinesStatus.ready) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = state.items;
          if (items.isEmpty) {
            return MedicineEmptyData(themeProvider: themeProvider);
          }
              return Column(
                children: <Widget>[
                  // Scrollable list of medicines
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.61,
                    width: double.infinity,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          for (var item in items)
                            Padding(
                              padding: const EdgeInsets.only(
                                  top: 8.0, left: 8, right: 8),
                              child: GestureDetector(
                                onTap: () {
                                  // Navigate to detailed view when medicine is tapped
                                  navigateToScreen(
                                      context,
                                      (context) =>
                                          MedicineViewScreen(medicineId: item.id));
                                },
                                child: Container(
                                  height: 70,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: textFieldFillColor(
                                      themeProvider.themeMode == ThemeMode.dark,
                                    ),
                                  ),
                                  width: MediaQuery.of(context).size.width * 1,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      // Medicine image
                                      Expanded(
                                        child: SizedBox(
                                          width: MediaQuery.of(context)
                                              .size
                                              .width *
                                              0.2,
                                          child: item.imagePath.isEmpty
                                              ? const Icon(Icons.medication)
                                              : Image(
                                            color: blackGrayColor(
                                                themeProvider.themeMode ==
                                                    ThemeMode.dark),
                                            image: AssetImage(
                                              item.imagePath,
                                            ),
                                            height: MediaQuery.of(context)
                                                .size
                                                .width *
                                                0.10,
                                            width: MediaQuery.of(context)
                                                .size
                                                .width *
                                                0.10,
                                          ),
                                        ),
                                      ),
                                      // Medicine info: name and quantity
                                      SizedBox(
                                        width:
                                        MediaQuery.of(context).size.width *
                                            0.70,
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              item.medicineName,
                                              style: kTextForScreensVerians(
                                                blackWhiteColor(
                                                    themeProvider.themeMode ==
                                                        ThemeMode.dark),
                                              ),
                                            ),
                                            // Show either a warning if no quantity is set or current quantity
                                            item.sumOfMedicine == -1
                                                ? const Text(
                                                'Add problems and refills.\nNo number of medicine has been set')
                                                : Text(
                                                'Add problems and refills.\nCurrent medicine number ${item.sumOfMedicine}'),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  // Add new medicine button
                  Padding(
                    padding: const EdgeInsets.only(top: 10.0),
                    child: CustomElevatedButton(
                      onPressed: () => navigateToScreen(
                          context, (context) => const FirstScreenQ()),
                      buttonText: 'Add Medicine',
                    ),
                  ),
                ],
              );
        });
  }
}

// Widget shown when no medicines exist in storage
class MedicineEmptyData extends StatelessWidget {
  const MedicineEmptyData({
    super.key,
    required this.themeProvider,
  });

  final ThemeState themeProvider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        // Main image for empty state
        Center(
          child: MainOpenImage(imageName: 'assets/images/mainMeds.png'),
        ),
        // Instruction text
        Text(
          'Here you can add your medication and schedule .',
          textAlign: TextAlign.center,
          style: kTextForMainScreens(
              whiteBlackColor(themeProvider.themeMode == ThemeMode.dark)),
        ),
        // Button to add medicine
        Padding(
          padding: const EdgeInsets.only(top: 216.0),
          child: CustomElevatedButton(
            onPressed: () {
              navigateToScreen(
                  context,
                      (context) => const FirstScreenQ());
            },
            buttonText: 'Add Medicine',
          ),
        ),
      ],
    );
  }
}
