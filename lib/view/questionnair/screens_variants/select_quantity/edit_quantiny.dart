import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../bloc/medicine_form/medicine_form_cubit.dart';
import '../../../../controller/headers/questionnairHeader.dart'; // Header widget for questionnaire screens
import 'numeric_input_screen_bases.dart'; // Base screen for numeric input

// Screen for editing the quantity of medicine taken per dose
class EditQuantity extends StatefulWidget {
  int myPointer; // Index of the medicine or dose being edited

  EditQuantity({Key? key, required this.myPointer}) : super(key: key);
  static const String id = 'EditQuantity'; // Unique route ID

  @override
  State<EditQuantity> createState() => _EditQuantityState();
}

class _EditQuantityState extends State<EditQuantity> {
  final TextEditingController _textEditingController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize the text field with the current quantity for this dose
    int? howManyMedicine =
        context.read<MedicineFormCubit>().state.dose(widget.myPointer);
    _textEditingController.text = (howManyMedicine ?? 0).toString();
  }

  // Save the entered value into the form
  void _saveValue() {
    String text = _textEditingController.text;

    int? parsedValue = int.tryParse(text); // Convert input to integer
    if (parsedValue != null) {
      setState(() {
context.read<MedicineFormCubit>().setDose(widget.myPointer, parsedValue);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return NumericInputScreenBases(
      // Top padding for screen layout
      myPadding: MediaQuery.of(context).size.height * 0.19,

      // Header widget with title and image
      myQuestionnairHeader: const QuestionnairHeader(
        myImagePath: 'assets/images/quantity.png',
        myText: 'Ηow much medicine is taken each time?',
      ),

      textEditingController: _textEditingController, // Controller for input field

      // Function called when the "Adjustment" button is pressed
      myOnPress: () {
        _saveValue(); // Save the entered quantity
        Navigator.pop(
            context,
context.read<MedicineFormCubit>().state.dose(widget.myPointer)); // Return value to previous screen
      },

      myTextOfTheButton: 'Adjustment', // Button text

      // Non-editable details field showing the medicine type
      details: SizedBox(
        width: 90,
        height: 25,
        child: IgnorePointer(
          child: TextField(
            readOnly: true,
            textAlign: TextAlign.center,
            textAlignVertical: TextAlignVertical.bottom,
            decoration: InputDecoration(
              filled: true,
              hintText: context.read<MedicineFormCubit>().state.type, // Shows medicine type
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                borderSide: BorderSide(width: 36),
              ),
            ),
          ),
        ),
      ),

      // Header space with instructions for user
      myHeaderSpace: const CommonDoseDescriptionContainer(
        myString:
        'Set the default dose. You can adjust it later for each reminder.',
      ),

      myFactionalityOfButton: true, // Indicates button has functionality
    );
  }
}
