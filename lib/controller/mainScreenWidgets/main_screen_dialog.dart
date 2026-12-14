import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/medicines/medicines_bloc.dart';
import '../../constants/constantTexts.dart';
import '../../core/formatters.dart';
import '../../view/helperScreensOfTheMain/edit_screen.dart';
import '../buttons/bigMainButtons/button_with_custom_colors_size.dart';
import '../models/simpleNavigator.dart';
import '../theme/themes.dart';

/// Dialog of one dose on the home screen: Take, Skip, Edit, Delete.
/// All actions go to the [MedicinesBloc].
class MainScreenSimpleDialog extends StatelessWidget {
  final int medicineId;
  final int cardNumber; // index of the dose

  const MainScreenSimpleDialog({
    super.key,
    required this.medicineId,
    required this.cardNumber,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;
    final medicine = context.select((MedicinesBloc b) => b.state.byId(medicineId));
    if (medicine == null || cardNumber >= medicine.doseCount) {
      return const SizedBox.shrink(); // deleted meanwhile
    }

    return SimpleDialog(
      contentPadding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
          width: MediaQuery.of(context).size.width * 0.8,
          child: Column(
            children: [
              // ---------------- HEADER SECTION ----------------
              _HeaderRow(
                themeProvider: themeProvider,
                onEdit: () {
                  final navigator = Navigator.of(context);
                  navigator.pop(); // close the dialog first
                  navigator.push(MaterialPageRoute(
                      builder: (_) => EditScreen(medicine: medicine)));
                },
                onDelete: () => showModalBottomSheet(
                  context: context,
                  builder: (_) => _DeleteBottomSheet(
                    themeProvider: themeProvider,
                    medicineName: medicine.medicineName,
                    myId: medicine.id,
                  ),
                ),
              ),

              // ---------------- MEDICINE INFO SECTION ----------------
              _MedicineInfoSection(
                themeProvider: themeProvider,
                imagePath: medicine.imagePath,
                medicineName: medicine.medicineName,
                myDateTime: medicine.dateTimeList[cardNumber],
                myMedicineNumber: medicine.pillList[cardNumber],
                medicineType: doseUnit(medicine.medicineType),
                specificInstructionsForMedication:
                    medicine.specificInstructionsForMedication,
                comments: medicine.comments,
              ),

              // ---------------- ACTION BUTTONS SECTION ----------------
              _ActionButtons(
                themeProvider: themeProvider,
                onSkip: () {
                  context.read<MedicinesBloc>().add(DoseSkipped(medicine.id));
                  Navigator.of(context).pop();
                },
                onTake: () {
                  // Lowers the quantity (when tracked), may show the refill
                  // reminder and refills the reminder window.
                  context
                      .read<MedicinesBloc>()
                      .add(DoseTaken(medicine.id, cardNumber));
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------- HEADER ROW ----------------
/// Contains Cancel, Delete, and Edit buttons
class _HeaderRow extends StatelessWidget {
  final ThemeState themeProvider;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _HeaderRow({
    required this.themeProvider,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: dialogColors(themeProvider.themeMode == ThemeMode.dark),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      height: MediaQuery.of(context).size.height * 0.075,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Cancel button
          IconButton(
            icon: const Icon(Icons.cancel),
            onPressed: () => Navigator.of(context).pop(),
          ),

          // Edit and delete buttons
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: onDelete,
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: onEdit,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------- MEDICINE INFO SECTION ----------------
/// Shows medicine image, name, time, dose, instructions
class _MedicineInfoSection extends StatelessWidget {
  final ThemeState themeProvider;
  final String imagePath;
  final String medicineName;
  final DateTime myDateTime;
  final int myMedicineNumber;
  final String medicineType;
  final String specificInstructionsForMedication;
  final String comments;

  const _MedicineInfoSection({
    required this.themeProvider,
    required this.imagePath,
    required this.medicineName,
    required this.myDateTime,
    required this.myMedicineNumber,
    required this.medicineType,
    required this.specificInstructionsForMedication,
    required this.comments,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: whiteBlackColor(themeProvider.themeMode == ThemeMode.dark),
      height: MediaQuery.of(context).size.height * 0.35,
      child: Column(
        children: [
          // Image + Medicine name
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Column(
              children: [
                if (imagePath.isNotEmpty)
                  Image.asset(
                    imagePath,
                    height: 30,
                    width: 30,
                    color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark),
                  ),
                Text(
                  medicineName,
                  style: TextStyle(
                    color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Date & Dose information
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Scheduled time
                Row(
                  children: [
                    const Icon(Icons.calendar_month),
                    Text(
                      'Scheduled for ${formatTime12(myDateTime)}',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Medicine dose and instructions
                Row(
                  children: [
                    const Icon(Icons.insert_drive_file_outlined),
                    Flexible(
                      child: Text(
                        'Take $myMedicineNumber $medicineType $specificInstructionsForMedication $comments',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- ACTION BUTTONS ----------------
/// Bottom row with Skip and Take actions
class _ActionButtons extends StatelessWidget {
  final ThemeState themeProvider;
  final VoidCallback onSkip;
  final VoidCallback onTake;

  const _ActionButtons({
    required this.themeProvider,
    required this.onSkip,
    required this.onTake,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: dialogColors(themeProvider.themeMode == ThemeMode.dark),
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Skip button
              GestureDetector(
                onTap: onSkip,
                child: const Column(
                  children: [Icon(Icons.cancel_outlined), Text('Skip')],
                ),
              ),
              const SizedBox(width: 50),
              // Take button
              GestureDetector(
                onTap: onTake,
                child: const Column(
                  children: [Icon(Icons.check_circle_outline), Text('Take')],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- DELETE BOTTOM SHEET ----------------
/// Confirmation dialog for deleting a medicine
class _DeleteBottomSheet extends StatelessWidget {
  final ThemeState themeProvider;
  final String medicineName;
  final int myId;

  const _DeleteBottomSheet({
    required this.themeProvider,
    required this.medicineName,
    required this.myId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.2,
      color: dialogColors(themeProvider.themeMode == ThemeMode.dark),
      child: Column(
        children: [
          const SizedBox(height: 36),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Are you sure you want to delete\n',
                  style: kTextForFifthScreen(
                      blackWhiteColor(themeProvider.themeMode == ThemeMode.dark)),
                ),
                TextSpan(
                  text: medicineName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark),
                  ),
                ),
                TextSpan(
                  text: ' ?',
                  style: TextStyle(
                    fontSize: 18,
                    color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Action buttons for bottom sheet
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _DeleteButton(
                text: 'Yes',
                themeProvider: themeProvider,
                onPressed: () {
                  // Cancels its reminders, deletes it locally and in
                  // Firestore (or on the next sync when offline).
                  context.read<MedicinesBloc>().add(MedicineDeleted(myId));
                  navigatorToTheScreenHolder(context, 0);
                },
              ),
              _DeleteButton(
                text: 'No',
                themeProvider: themeProvider,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------- DELETE BUTTON ----------------
/// Styled button used in delete bottom sheet
class _DeleteButton extends StatelessWidget {
  final String text;
  final ThemeState themeProvider;
  final VoidCallback onPressed;

  const _DeleteButton({
    required this.text,
    required this.themeProvider,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: customButtonWithColors(
        70,
        30,
        superdarkGreyWhiteColor(themeProvider.themeMode == ThemeMode.dark),
        themeProvider.themeMode == ThemeMode.dark ? Colors.grey : Colors.lightBlue,
      ),
      onPressed: onPressed,
      child: Text(
        text,
        style: TextStyle(
          color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark),
        ),
      ),
    );
  }
}
