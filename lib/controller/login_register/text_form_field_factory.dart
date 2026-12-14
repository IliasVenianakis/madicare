import 'package:flutter/material.dart';

///--------------------------------------------------------------
/// A reusable custom text field with optional password and email factory constructors.
/// Supports validation, icons, and keyboard type configuration.
class CustomSimpleTextField extends StatelessWidget {
  final Function(String)? onChanged;        // Callback when the text changes
  final String myLabel;                      // Label shown above the text field
  final Icon myIcon;                          // Icon to display at the end of the field
  final TextInputType myKeyboardType;        // Keyboard type (text, email, number, etc.)
  final TextEditingController controller;    // Controller to manage the text
  final String myErrorText;                  // Error text if validation fails
  final String hintText;                      // Hint text inside the text field

  const CustomSimpleTextField({
    super.key,
    required this.onChanged,
    required this.myLabel,
    required this.myIcon,
    required this.myKeyboardType,
    required this.controller,
    required this.myErrorText,
    required this.hintText,
  });

  /// Factory constructor for password fields
  factory CustomSimpleTextField.password({
    required Function(String)? onChanged,
    required String myLabel,
    required Icon myIcon,
    required TextEditingController controller,
    required String myErrorText,
    required String hintText,
  }) {
    return CustomSimpleTextField(
      onChanged: onChanged,
      myLabel: myLabel,
      myIcon: myIcon,
      myKeyboardType: TextInputType.visiblePassword,
      controller: controller,
      myErrorText: myErrorText,
      hintText: hintText,
    );
  }

  /// Factory constructor for email fields
  factory CustomSimpleTextField.mail({
    required Function(String)? onChanged,
    required String myLabel,
    required Icon myIcon,
    required TextEditingController controller,
    required String myErrorText,
    required String hintText,
  }) {
    return CustomSimpleTextField(
      onChanged: onChanged,
      myLabel: myLabel,
      myIcon: myIcon,
      myKeyboardType: TextInputType.emailAddress,
      controller: controller,
      myErrorText: myErrorText,
      hintText: hintText,
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: myKeyboardType,
      obscureText: myKeyboardType == TextInputType.visiblePassword, // Hide text if password
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return myErrorText; // Show error if empty
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: myLabel,
        hintText: hintText,
        suffixIcon: myIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0), // Rounded corners
          borderSide: BorderSide(
            color: Colors.grey.withOpacity(0.5), // Light grey border
          ),
        ),
      ),
    );
  }
}
