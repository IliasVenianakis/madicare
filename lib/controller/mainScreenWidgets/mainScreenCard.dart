import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../constants/constantTexts.dart';
import '../../core/formatters.dart';
import '../../data/models/medicine.dart';
import '../theme/themes.dart';
import 'main_screen_dialog.dart';

/// Card of one dose on the home screen. Tapping it opens the dialog with
/// Take / Skip / Edit / Delete.
class MyDialog extends StatelessWidget {
  const MyDialog({super.key, required this.medicine, required this.cardNumber});

  final Medicine medicine;

  /// Index of the dose inside the medicine (0 = first time of the day).
  final int cardNumber;

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().state.isDark;
    final time = medicine.dateTimeList[cardNumber];
    final dose = medicine.pillList[cardNumber];

    return GestureDetector(
      onTap: () => showDialog(
        context: context,
        builder: (_) => MainScreenSimpleDialog(
            medicineId: medicine.id, cardNumber: cardNumber),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: textFieldFillColor(isDark),
        ),
        width: double.infinity,
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(
              child: medicine.imagePath.isEmpty
                  ? const Icon(Icons.medication)
                  : Image.asset(
                      medicine.imagePath,
                      height: MediaQuery.of(context).size.width * 0.10,
                      width: MediaQuery.of(context).size.width * 0.10,
                      color: blackGrayColor(isDark),
                    ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.58,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(medicine.medicineName,
                      style: kTextForScreensVerians(blackWhiteColor(isDark))),
                  Text('Take $dose ${doseUnit(medicine.medicineType)} '
                      '${medicine.specificInstructionsForMedication}'),
                  if (medicine.comments.isNotEmpty) Text(medicine.comments),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.2,
                child: Text(
                  formatTime12(time),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
