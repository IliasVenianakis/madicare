import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../theme/themes.dart';

// Stateful widget for showing medication instructions with radio buttons and comments
class InstructionsCard extends StatefulWidget {
  final String initialFood;       // initial food timing selection
  final String initialComments;   // initial comments text

  const InstructionsCard({
    Key? key,
    required this.initialFood,
    required this.initialComments,
  }) : super(key: key);

  @override
  State<InstructionsCard> createState() => _InstructionsCardState();
}

class _InstructionsCardState extends State<InstructionsCard> {
  late TextEditingController commentsController; // controller for comments input
  bool isExpanded = false;                        // tracks if the card is expanded
  late String selectedFood;                       // current food selection

  @override
  void initState() {
    super.initState();
    // Initialize local state from widget parameters
    selectedFood = widget.initialFood;
    commentsController = TextEditingController(text: widget.initialComments);
  }

  @override
  void dispose() {
    commentsController.dispose(); // dispose the controller to free resources
    super.dispose();
  }

  // Converts a food string into an integer value for the radio buttons
  int _foodValue(String food) {
    switch (food) {
      case 'Before food':
      case 'Before eating':
        return 1;
      case 'While eating':
        return 2;
      case 'After food':
      case 'After eating':
        return 3;
      default:
        return 4; // "Doesn't matter" or empty
    }
  }

  // Updates the local state and sends the selected value to the form
  void _updateFood(String food) {
    setState(() {
      selectedFood = food;
      context.read<MedicineFormCubit>().setFoodInstructions(food);
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;
    final textColor = blackWhiteColor(themeProvider.themeMode == ThemeMode.dark);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Card(
        elevation: 5,
        child: ExpansionTile(
          title: Text(
            'Instructions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          // When collapsed, show a summary of the selection and comments
          subtitle: !isExpanded
              ? Text(
            '${selectedFood.isEmpty ? "Doesn\'t matter" : selectedFood} ${commentsController.text}',
          )
              : null,
          onExpansionChanged: (expanded) => setState(() => isExpanded = expanded),
          children: [
            // Radio buttons for selecting when medication should be taken
            _buildRadioOption('Before eating'),
            _buildRadioOption('While eating'),
            _buildRadioOption('After eating'),
            _buildRadioOption('Doesn\'t matter'),

            const Divider(height: 1, color: Colors.black),

            // Text field for additional comments
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: TextFormField(
                controller: commentsController,
                onChanged: (value) => context.read<MedicineFormCubit>().setComments(value),
                decoration: const InputDecoration(hintText: 'Add comments'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build a radio option row
  Widget _buildRadioOption(String label) {
    return Row(
      children: [
        Radio<int>(
          value: _foodValue(label),
          groupValue: _foodValue(selectedFood),
          // If "Doesn't matter" is selected, store as empty string
          // Stored with the same words the questionnaire uses.
          onChanged: (_) => _updateFood(const {
                'Before eating': 'Before food',
                'After eating': 'After food',
                "Doesn't matter": '',
              }[label] ??
              label),
        ),
        Text(label),
      ],
    );
  }
}
