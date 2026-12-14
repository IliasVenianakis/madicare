import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';

/// Dialog widget to select a day interval for medication schedule
class SelectDayPaternDialog extends StatefulWidget {
  SelectDayPaternDialog({super.key});

  @override
  State<SelectDayPaternDialog> createState() => _SelectDayPaternDialogState();
}

/// Global variable to store the interval value (minimum 2 days)
int value = 2;

class _SelectDayPaternDialogState extends State<SelectDayPaternDialog> {
  @override
  void initState() {
    super.initState();
    // Start from the interval already chosen; "Cancel" keeps the old rule.
    final current = context.read<MedicineFormCubit>().state.everyXDays;
    if (current >= 2) value = current;
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.3,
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
                      'Set days interval',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),

                  // Spacing and interval selector
                  Padding(
                    padding: const EdgeInsets.only(top: 60.0, bottom: 50),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Decrement button
                            GestureDetector(
                              child: const Icon(Icons.remove),
                              onTap: () {
                                setState(() {
                                  if (value > 2) {
                                    value--; // Minimum interval is 2 days
                                  }
                                });
                              },
                            ),

                            // Display current interval
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'every $value days',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w400),
                              ),
                            ),

                            // Increment button
                            GestureDetector(
                              child: const Icon(Icons.add),
                              onTap: () {
                                setState(() {
                                  value++; // Increase interval
                                });
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Bottom buttons: CANCEL / SET
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0, right: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        // Cancel button closes dialog without saving
                        Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: const Text('CANCEL'),
                          ),
                        ),
                        // Set button saves the selected interval to the form
                        GestureDetector(
                          onTap: () {
                            context.read<MedicineFormCubit>().setEveryXDays(value);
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
