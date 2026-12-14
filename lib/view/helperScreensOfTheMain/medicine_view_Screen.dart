import 'dart:developer';
import 'package:flutter/material.dart';
import '../../core/formatters.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../constants/constantTexts.dart';
import '../../controller/models/simpleNavigator.dart';
import '../../controller/buttons/bigMainButtons/button_with_custom_colors_size.dart';
import '../../controller/edit_Screen_componets/editScreenDialogs/select_integer_factory_dialog.dart';
import '../../controller/theme/themes.dart';
import 'edit_screen.dart';
import 'package:medicare/bloc/medicines/medicines_bloc.dart';
import 'package:medicare/data/models/medicine.dart';
import 'package:medicare/notifications/recurrence.dart';

// ---------------------------- MEDICINE VIEW SCREEN ----------------------------
// Displays detailed information about a single medicine
class MedicineViewScreen extends StatefulWidget {
  const MedicineViewScreen({Key? key, required this.medicineId}) : super(key: key);

  /// The medicine is read from the MedicinesBloc, so this screen always
  /// shows the saved values (also after a sync or a "take").
  final int medicineId;

  static const String id = 'MedicineViewScreen';

  @override
  State<MedicineViewScreen> createState() => _MedicineViewScreenState();
}

class _MedicineViewScreenState extends State<MedicineViewScreen> {
  late TextEditingController sideEffectsController;

  /// Quantity being edited with "Refill" (saved with "Finished").
  late int currentMedicineNumber;

  // ---------------------------- LIFECYCLE ----------------------------
  @override
  void initState() {
    super.initState();
    final m = context.read<MedicinesBloc>().state.byId(widget.medicineId);
    currentMedicineNumber = m?.sumOfMedicine ?? -1;
    sideEffectsController = TextEditingController(text: m?.complains ?? '');
  }

  @override
  void dispose() {
    // Dispose controller
    sideEffectsController.dispose();
    super.dispose();
  }

  // ---------------------------- HELPER METHODS ----------------------------
  String showReminders(Medicine m) => Recurrence.of(m).describe();

  // ---------------------------- ICONS ----------------------------
  GestureDetector editIcon(ThemeState themeProvider, BuildContext context, Medicine m) {
    return GestureDetector(
      child: Icon(Icons.edit,
          color: greyWhiteColor(themeProvider.themeMode == ThemeMode.dark)),
      onTap: () => navigateToScreen(context, (context) => EditScreen(medicine: m)),
    );
  }

  GestureDetector deleteIcon(ThemeState themeProvider, BuildContext context, Medicine m) {
    // Show a confirmation snackbar to delete medicine
    return GestureDetector(
      child: Icon(Icons.delete,
          color: greyWhiteColor(themeProvider.themeMode == ThemeMode.dark)),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 30),
            backgroundColor: themeProvider.themeMode != ThemeMode.dark
                ? const Color(0xFF000080)
                : const Color.fromRGBO(29, 62, 93, 1),
            content: Column(
              children: [
                Text(
                  textAlign: TextAlign.center,
                  'Are you sure you want to delete this medicine?',
                  style: kTextForMainScreens(Colors.white),
                ),
                Padding(
                  padding: EdgeInsets.only(
                      left: MediaQuery.of(context).size.width * 0.10,
                      right: MediaQuery.of(context).size.width * 0.10,
                      top: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          // Reminders, local file and Firestore in one step
                          context.read<MedicinesBloc>().add(MedicineDeleted(m.id));
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          navigatorToTheScreenHolder(context, 2);
                        },
                        style: customButtonWithColors(
                            120,
                            30,
                            greyWhiteColor(
                                themeProvider.themeMode == ThemeMode.dark),
                            themeProvider.themeMode == ThemeMode.dark
                                ? Colors.grey
                                : Colors.lightBlue),
                        child: const Text('Yes'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        },
                        style: customButtonWithColors(
                            120,
                            30,
                            greyWhiteColor(
                                themeProvider.themeMode == ThemeMode.dark),
                            themeProvider.themeMode == ThemeMode.dark
                                ? Colors.grey
                                : Colors.lightBlue),
                        child: const Text('No'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> openDialogRefill(BuildContext context) async {
    // Opens a dialog to select refill amount
    int? result = await showDialog<int>(
      context: context,
      builder: (BuildContext context) {
        return SelecterOfMedicineDurationDialog.fromInteger(
          initialDuration: currentMedicineNumber == -1
              ? 0
              : currentMedicineNumber,
          title: 'Refill your prescription',
          subText:
          'You currently have ${currentMedicineNumber == -1 ? 0 : currentMedicineNumber} remaining',
        );
      },
    );

    if (result != null) {
      setState(() {
        // Adds the refill; "not tracked" (-1) counts as 0
        currentMedicineNumber =
            (currentMedicineNumber < 0 ? 0 : currentMedicineNumber) + result;
      });
      log('New refill duration: $result');
    } else {
      log('Dialog was dismissed without setting a new duration');
    }
  }

  // ---------------------------- BUILD METHOD ----------------------------
  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;
    final m = context.select((MedicinesBloc b) => b.state.byId(widget.medicineId));
    if (m == null) {
      // Deleted (e.g. from another device during a sync).
      return const Scaffold(body: Center(child: Text('This medicine was deleted')));
    }

    return Builder(builder: (context) {
      return Scaffold(
        backgroundColor:
        themeProvider.themeMode == ThemeMode.dark ? Colors.black : Colors.white,

        // ---------------------------- APPBAR ----------------------------
        appBar: AppBar(
          backgroundColor: themeProvider.themeMode == ThemeMode.dark
              ? const Color.fromRGBO(29, 62, 93, 1).withOpacity(0.7)
              : Colors.orange,
          toolbarHeight: MediaQuery.of(context).size.height * 0.2,
          elevation: 2,
          centerTitle: false,
          automaticallyImplyLeading: false,
          title: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Top Row: Back, Delete, Edit
                Padding(
                  padding: const EdgeInsets.only(bottom: 35.0, top: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      GestureDetector(
                        child: Icon(Icons.arrow_back,
                            color: greyWhiteColor(
                                themeProvider.themeMode == ThemeMode.dark)),
                        onTap: () {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          Navigator.pop(context);
                        },
                      ),
                      Row(
                        children: [
                          deleteIcon(themeProvider, context, m),
                          Padding(
                            padding: const EdgeInsets.only(left: 24.0, right: 8),
                            child: editIcon(themeProvider, context, m),
                          ),
                        ],
                      )
                    ],
                  ),
                ),

                // Medicine Image + Name + Dose + Type
                Row(
                  children: <Widget>[
                    Image(
                      color: greyWhiteColor(
                          themeProvider.themeMode == ThemeMode.dark),
                      image: AssetImage(m.imagePath),
                      width: 40,
                      height: 40,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.medicineName,
                            style: TextStyle(
                                color: greyWhiteColor(
                                    themeProvider.themeMode == ThemeMode.dark)),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Row(
                              children: [
                                for (int i = 0;
                                i < m.pillList.length;
                                i++)
                                  Text(
                                    '${m.pillList[i]},',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: greyWhiteColor(
                                            themeProvider.themeMode ==
                                                ThemeMode.dark)),
                                  ),
                                Text(
doseUnit(m.medicineType),
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: greyWhiteColor(
                                          themeProvider.themeMode ==
                                              ThemeMode.dark)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),

        // ---------------------------- BODY ----------------------------
        body: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              // Main medicine info container
              Padding(
                padding: const EdgeInsets.only(top: 16, left: 16.0),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // Prescription Refill section
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Prescription Refill',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  ElevatedButton(
                                    style: customButtonWithColors(
                                        90,
                                        30,
                                        themeProvider.themeMode ==
                                            ThemeMode.dark
                                            ? const Color.fromRGBO(
                                            29, 62, 93, 1)
                                            .withOpacity(0.7)
                                            : Colors.orange,
                                        themeProvider.themeMode ==
                                            ThemeMode.dark
                                            ? Colors.grey
                                            : Colors.lightBlue),
                                    onPressed: () {
                                      openDialogRefill(context);
                                    },
                                    child: const Text(
                                      'Refill',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  )
                                ],
                              ),
                            ),
                            // Display current medicine quantity
                            currentMedicineNumber == -1
                                ? const Text('')
                                : Text(
                                '${currentMedicineNumber} ${doseUnit(m.medicineType)} left'),
                            // Display refill reminder
                            m.sumOfMedicineThatNeedsReminder == -1
                                ? const Text('No refill reminder')
                                : Text(
                                'You have refill reminder when the medicine is equal to ${m.sumOfMedicineThatNeedsReminder}'),
                          ],
                        ),
                      ),

                      // Instructions
                      const SizedBox(height: 24),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 4.0),
                        child: Text(
                          'How to use',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      if (m.comments == '' && m.specificInstructionsForMedication == '')
                        const Text('No specific instruction')
                      else
                        Text('${m.specificInstructionsForMedication} ${m.comments}'),

                      // Reminders
                      const SizedBox(height: 24),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 4.0),
                        child: Text('Reminders', style: TextStyle(color: Colors.grey)),
                      ),
                      m.isOngoing
                          ? Text(
                          '${showReminders(m)}, take for unlimited ammount of time')
                          : Text(
                          '${showReminders(m)}, take till ${m.endingDate.month}/${m.endingDate.day}/${m.endingDate.year}'),
                      for (int i = 0; i < m.doseCount; i++)
                        Text(
                            '${hour12(m.dateTimeList[i].hour).toString().padLeft(2, '0')}:${m.dateTimeList[i].minute.toString().padLeft(2, '0')} ${amPm(m.dateTimeList[i].hour)} take ${m.pillList[i]} ${doseUnit(m.medicineType)}'),

                      // Side effects section
                      const SizedBox(height: 24),
                      const Text('Side effects', style: TextStyle(color: Colors.grey)),
                      Padding(
                        padding: const EdgeInsets.only(right: 8.0, top: 8),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height * 0.12,
                          width: MediaQuery.of(context).size.width * 0.90,
                          child: TextFormField(
                            minLines: 5,
                            maxLines: 5,
                            style: const TextStyle(fontSize: 18),
                            controller: sideEffectsController,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: themeProvider.themeMode ==
                                  ThemeMode.dark
                                  ? const Color.fromARGB(255, 50, 50, 50)
                                  : const Color.fromARGB(255, 230, 230, 230),
                              hintText: 'Enter possible drug side effects',
                            ),
                            onChanged: (value) {
                              log(sideEffectsController.text);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Finished Button
              ElevatedButton(
                onPressed: () {
                  // Saves side effects and quantity (local + Firestore).
                  context.read<MedicinesBloc>().add(MedicineSaved(m.copyWith(
                        complains: sideEffectsController.text,
                        sumOfMedicine: currentMedicineNumber,
                      )));
                  navigatorToTheScreenHolder(context, 2);
                },
                style: customButtonWithColors(
                    305,
                    55,
                    themeProvider.themeMode == ThemeMode.dark
                        ? const Color.fromRGBO(29, 62, 93, 1).withOpacity(0.7)
                        : Colors.orange,
                    themeProvider.themeMode == ThemeMode.dark
                        ? Colors.grey
                        : Colors.lightBlue),
                child: const Text(
                  'Finished',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
