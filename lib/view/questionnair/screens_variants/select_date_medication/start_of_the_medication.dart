
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../bloc/medicine_form/medicine_form_cubit.dart';

import '../../../../controller/models/simpleNavigator.dart';
import '../duration_of_med.dart';
import 'dateMedicationTemplate.dart';

class StartOfTheMedication extends StatelessWidget {

  StartOfTheMedication({Key? key}) : super(key: key);

  DateTime selectedDate = DateTime.now(); // Default initial date is today

  @override
  Widget build(BuildContext context) {
    return DateMedicationTemplate(
      onMedicineNameChanged: (newDate) {
        context.read<MedicineFormCubit>().setStartDate(newDate); // Save selected start date
      },
      myTime: selectedDate, // Initial date shown in the picker
      headerText: 'Definition of start date.', // Header for the screen
      onPressedButtonText: 'Next', // Button label at bottom
      onPressed: () {
        navigateToScreen(
          context,
              (context) => DurationOfMed(
            
          ),
        );
      },
    );
  }
}
