import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import '../../../view/questionnair/screens_variants/specific_days_of_the_weak.dart';

/// Dialog for selecting specific days of the week
class SelectDaysDialog extends StatefulWidget {
  SelectDaysDialog({super.key});

  @override
  State<SelectDaysDialog> createState() => _SelectDaysDialogState();
}

/// Global variable to hold the currently selected days (1 = Monday, ..., 7 = Sunday)
Set<int> selectedValues = {};

class _SelectDaysDialogState extends State<SelectDaysDialog> {
  @override
  void initState() {
    super.initState();
    // Reset selected days when the dialog opens
    selectedValues = {};
  }

  @override
  Widget build(BuildContext context) {
    // Toggle a day in the selected set
    void toggleSelectedValue(int value) {
      setState(() {
        if (selectedValues.contains(value)) {
          selectedValues.remove(value); // Remove if already selected
        } else {
          selectedValues.add(value); // Add if not selected
        }
      });
    }

    // Check if a day is selected
    bool isSelected(int value) {
      return selectedValues.contains(value);
    }

    return SimpleDialog(
      contentPadding: const EdgeInsets.all(0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.65,
          width: MediaQuery.of(context).size.width * 0.8,
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.only(top: 16.0, left: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dialog title
                  const Align(
                    alignment: Alignment.center,
                    child: Text(
                      'Pick Days',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),

                  // Each weekday is a selectable button using WeekDaysPicker
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: WeekDaysPicker(
                      text: 'Monday',
                      onPressed: () => toggleSelectedValue(1),
                      check: isSelected(1),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: WeekDaysPicker(
                      text: 'Tuesday',
                      onPressed: () => toggleSelectedValue(2),
                      check: isSelected(2),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: WeekDaysPicker(
                      text: 'Wednesday',
                      onPressed: () => toggleSelectedValue(3),
                      check: isSelected(3),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: WeekDaysPicker(
                      text: 'Thursday',
                      onPressed: () => toggleSelectedValue(4),
                      check: isSelected(4),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: WeekDaysPicker(
                      text: 'Friday',
                      onPressed: () => toggleSelectedValue(5),
                      check: isSelected(5),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: WeekDaysPicker(
                      text: 'Saturday',
                      onPressed: () => toggleSelectedValue(6),
                      check: isSelected(6),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: WeekDaysPicker(
                      text: 'Sunday',
                      onPressed: () => toggleSelectedValue(7),
                      check: isSelected(7),
                    ),
                  ),

                  // Bottom action buttons
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0, right: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        // Cancel button closes dialog without saving
                        Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text('CANCEL'),
                          ),
                        ),
                        // Set button saves selected days to the form
                        GestureDetector(
                          onTap: () {
                            log('Selected days of week: ${selectedValues.toString()}');
                            // Sort the days before saving
                            final sortedDays = selectedValues.toList()..sort();
                            context.read<MedicineFormCubit>().setWeekdays(sortedDays.toSet());
                            Navigator.pop(context);
                          },
                          child: const Text('SET'),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
