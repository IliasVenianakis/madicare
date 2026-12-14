import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../theme/themes.dart';
import 'package:medicare/bloc/medicine_form/medicine_form_cubit.dart';

/// A card widget that allows users to set refill reminders for a medication.
///
/// Shows two inputs inside an [ExpansionTile]:
/// 1. Current medicine quantity.
/// 2. Refill reminder quantity.
class RefillMedicineCard extends StatefulWidget {
  int refillMedicineRimander;     // Quantity for refill reminder
  int currentMedicineNumber;      // Current medicine quantity

  RefillMedicineCard({
    required this.currentMedicineNumber,
    required this.refillMedicineRimander,
    super.key,
  });

  @override
  State<RefillMedicineCard> createState() => _RefillMedicineCardState();
}

class _RefillMedicineCardState extends State<RefillMedicineCard> {
  late TextEditingController currentMedicineNumberController;
  late TextEditingController refillMedicineRimanderController;

  @override
  void initState() {
    super.initState();

    // Initialize controllers with existing values or empty string if -1
    currentMedicineNumberController = TextEditingController(
      text: widget.currentMedicineNumber != -1
          ? widget.currentMedicineNumber.toString()
          : '',
    );

    refillMedicineRimanderController = TextEditingController(
      text: widget.refillMedicineRimander != -1
          ? widget.refillMedicineRimander.toString()
          : '',
    );
  }

  @override
  void dispose() {
    // Dispose controllers to free resources
    currentMedicineNumberController.dispose();
    refillMedicineRimanderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Card(
        elevation: 5,
        child: ExpansionTile(
          // Show different subtitle text depending on whether reminders are on
          subtitle: widget.currentMedicineNumber == -1
              ? const Text('Refill reminders are off')
              : const Text('Refill reminders are on'),

          title: Text(
            'Prescription Refill',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark),
            ),
          ),

          // Children widgets inside the expanded tile
          children: <Widget>[
            // Input for current medicine quantity
            Column(
              children: [
                const Text('Enter the current medicine quantity.'),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.7,
                  child: TextFormField(
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18),
                    controller: currentMedicineNumberController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: themeProvider.themeMode == ThemeMode.dark
                          ? const Color.fromARGB(255, 50, 50, 50)
                          : const Color.fromARGB(255, 230, 230, 230),
                      hintText: 'The current number is not set',
                    ),
                    onChanged: (value) {
                      setState(() {
                        // If input is empty, set to -1 in the form
                        context.read<MedicineFormCubit>().setQuantity(
                            int.tryParse(currentMedicineNumberController.text) ??
                                -1);
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Input for refill reminder quantity
            Column(
              children: [
                const Text('Enter the refill reminder quantity.'),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.7,
                  child: TextFormField(
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 18),
                    controller: refillMedicineRimanderController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: themeProvider.themeMode == ThemeMode.dark
                          ? const Color.fromARGB(255, 50, 50, 50)
                          : const Color.fromARGB(255, 230, 230, 230),
                      hintText: 'The reminder number is not set',
                    ),
                    onChanged: (value) {
                      setState(() {
                        // If input is empty, set to -1 in the form
                        context.read<MedicineFormCubit>().setRefillThreshold(
                            int.tryParse(refillMedicineRimanderController.text) ??
                                -1);
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
