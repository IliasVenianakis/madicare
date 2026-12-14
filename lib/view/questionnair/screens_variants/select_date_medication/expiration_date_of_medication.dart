import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../bloc/medicine_form/medicine_form_cubit.dart';

import '../../../../controller/models/simpleNavigator.dart';
import 'dateMedicationTemplate.dart';

class ExpirationDateOfMedication extends StatelessWidget {
  static const String id = 'ExpirationDateOfMedication'; // Route ID

  const ExpirationDateOfMedication({Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    DateTime startingDate =
    context.read<MedicineFormCubit>().state.startDate; // Fetch the medicine start date

    return DateMedicationTemplate(
      myTime: startingDate, // Initial selected date is the start date
      onMedicineNameChanged: (newDate) {
        context.read<MedicineFormCubit>().setEndDate(newDate); // Update the ending/expiration date
      },
      headerText: 'When the medication may end.', // Header text displayed
      onPressedButtonText: 'Adjustment', // Text for bottom action button
      onPressed: () {
        returnToSummary(context);
      },
    );
  }
}
