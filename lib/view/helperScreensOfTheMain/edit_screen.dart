import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/medicine_form/medicine_form_cubit.dart';
import '../../bloc/medicines/medicines_bloc.dart';
import '../../controller/appBar/secondAppBar.dart';
import '../../controller/buttons/bigMainButtons/bigMainButton.dart';
import '../../controller/edit_Screen_componets/edit_screen_cards/comments_instructions_card.dart';
import '../../controller/edit_Screen_componets/edit_screen_cards/name_card.dart';
import '../../controller/edit_Screen_componets/edit_screen_cards/refill_card.dart';
import '../../controller/edit_Screen_componets/edit_screen_cards/select_day_card.dart';
import '../../controller/edit_Screen_componets/edit_screen_cards/select_time.dart';
import '../../controller/edit_Screen_componets/edit_screen_cards/side_effects_cart.dart';
import '../../controller/models/simpleNavigator.dart';
import '../../controller/theme/themes.dart';
import '../../data/models/medicine.dart';

/// Edits a saved medicine. The cards write their changes to the
/// [MedicineFormCubit]; "Save" sends the result to the [MedicinesBloc],
/// which stores it and re-creates the reminders.
class EditScreen extends StatefulWidget {
  const EditScreen({super.key, required this.medicine});

  final Medicine medicine;

  static const String id = 'EditScreen';

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  @override
  void initState() {
    super.initState();
    // Start from the saved values.
    context.read<MedicineFormCubit>().loadFrom(widget.medicine);
  }

  void _save() {
    final owner = context.read<AuthBloc>().state.email;
    final edited = context.read<MedicineFormCubit>().state.toMedicine(owner);
    context.read<MedicinesBloc>().add(MedicineSaved(edited));
    context.read<MedicineFormCubit>().reset();
    navigatorToTheScreenHolder(context, 2);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>().state;
    final m = widget.medicine;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: SecondCustomAppBar(
        secondMenuContext: context,
        myLabel: 'Edit Medication',
        myBool: theme.isDark,
      ),
      body: Column(
        children: [
          Expanded(
            child: SizedBox(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.8,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(top: 30.0, left: 20, right: 20),
                  child: Column(children: <Widget>[
                    NameCard(
                      inputType: InputType.defaultInput,
                      medicineName: m.medicineName,
                      title: 'Medication Name',
                      hintText: 'Enter medication name',
                      onMedicineNameChanged: (newName) =>
                          context.read<MedicineFormCubit>().setName(newName),
                    ),
                    SideEffectCard(initialSideEffects: m.complains),
                    ReminderTimesCard(medicineType: m.medicineType),
                    SelectDaysCard(
                      daysOfTheWeek: m.daysOfTheWeek,
                      endingDate: m.endingDate,
                      everyXday: m.daysOfEveryXDays,
                      everyXmonth: m.daysOfEveryXMonths,
                      everyXweek: m.daysOfEveryXWeeks,
                      startingDate: m.startingDate,
                      whatDay: m.daysOfMedicine,
                    ),
                    InstructionsCard(
                      initialFood: m.specificInstructionsForMedication,
                      initialComments: m.comments,
                    ),
                    RefillMedicineCard(
                      currentMedicineNumber: m.sumOfMedicine,
                      refillMedicineRimander: m.sumOfMedicineThatNeedsReminder,
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ],
      ),
      // Always visible at the bottom, also with a card expanded
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            heightFactor: 1,
            child: CustomElevatedButton(buttonText: 'Save', onPressed: _save),
          ),
        ),
      ),
    );
  }
}
