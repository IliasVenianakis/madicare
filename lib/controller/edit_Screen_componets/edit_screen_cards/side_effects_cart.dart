import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../theme/themes.dart';

/// A card widget to input possible side effects of a medication.
class SideEffectCard extends StatefulWidget {
  final String initialSideEffects;

  const SideEffectCard({
    Key? key,
    required this.initialSideEffects,
  }) : super(key: key);

  @override
  State<SideEffectCard> createState() => _SideEffectCardState();
}

class _SideEffectCardState extends State<SideEffectCard> {
  late TextEditingController _sideEffectsController;

  @override
  void initState() {
    super.initState();
    // Initialize the controller with the provided initial side effects
    _sideEffectsController = TextEditingController(text: widget.initialSideEffects);
  }

  @override
  void dispose() {
    _sideEffectsController.dispose();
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
          title: Text(
            'Possible Drug Side Effects',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark),
            ),
          ),
          children: [
            SizedBox(
              height: 200,
              width: MediaQuery.of(context).size.width * 0.8,
              child: TextFormField(
                controller: _sideEffectsController,
                minLines: 8,
                maxLines: 8,
                style: const TextStyle(fontSize: 18),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: themeProvider.themeMode == ThemeMode.dark
                      ? const Color.fromARGB(255, 50, 50, 50)
                      : const Color.fromARGB(255, 230, 230, 230),
                  hintText: 'Enter possible drug side effects',
                ),
                onChanged: (value) {
                  // Update the value in the form whenever the user types
                  context.read<MedicineFormCubit>().setComplains(value);
                  setState(() {}); // Refresh the UI if needed
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
