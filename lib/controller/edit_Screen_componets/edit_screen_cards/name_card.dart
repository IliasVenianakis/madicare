import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../theme/themes.dart';

// Enum to define the type of input for the TextFormField
enum InputType { defaultInput, onlyDigits, email }

class NameCard extends StatefulWidget {
  String medicineName; // current text value
  String title;        // card title
  String hintText;     // hint for input field
  InputType inputType; // type of input
  int? wordLength;     // optional max length for input
  Function(String) onMedicineNameChanged; // callback when input changes

  NameCard({
    Key? key,
    required this.inputType,
    required this.medicineName,
    required this.title,
    required this.hintText,
    required this.onMedicineNameChanged,
    this.wordLength,
  }) : super(key: key);

  @override
  State<NameCard> createState() => _NameCardState();
}

// Global variable to track expansion state
bool nameExpansionTileState = false;

class _NameCardState extends State<NameCard> {
  late TextEditingController medicineNameController; // controller for the text field
  List<TextInputFormatter>? inputFormatters;          // optional input formatters
  late TextInputType keyboardType;                    // keyboard type

  @override
  void initState() {
    super.initState();
    medicineNameController = TextEditingController(text: widget.medicineName);
    type(); // setup keyboard type and input formatters
  }

  @override
  void dispose() {
    medicineNameController.dispose(); // free controller resources
    nameExpansionTileState = false;   // reset expansion state
    super.dispose();
  }

  // Set keyboard type and input formatters based on InputType
  void type() {
    switch (widget.inputType) {
      case InputType.onlyDigits:
        keyboardType = TextInputType.number;
        inputFormatters = <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
        ];
        break;
      case InputType.email:
        keyboardType = TextInputType.emailAddress;
        break;
      case InputType.defaultInput:
      default:
        keyboardType = TextInputType.text;
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Card(
        elevation: 5,
        child: ExpansionTile(
          // Track expansion changes
          onExpansionChanged: (bool expanded) {
            setState(() {
              nameExpansionTileState = expanded;
            });
          },
          title: Text(
            widget.title,
            style: TextStyle(
              color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          // When collapsed, show current medicine name as subtitle
          subtitle: !nameExpansionTileState
              ? Text(widget.medicineName)
              : const Text(''),
          children: <Widget>[
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.08,
              width: MediaQuery.of(context).size.width * 0.8,
              child: TextFormField(
                maxLength: widget.wordLength,      // enforce max length if provided
                keyboardType: keyboardType,        // set appropriate keyboard
                inputFormatters: inputFormatters,  // apply input filters
                style: const TextStyle(fontSize: 18),
                controller: medicineNameController,
                decoration: InputDecoration(
                  border: const UnderlineInputBorder(),
                  hintText: widget.hintText,
                ),
                onChanged: (value) {
                  // Trigger callback when text changes
                  setState(() {
                    widget.onMedicineNameChanged(medicineNameController.text);
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
