import 'package:flutter/material.dart';

/// Returns a customizable ButtonStyle for ElevatedButtons
/// with rounded corners, fixed size, and pressed/disabled colors.
ButtonStyle customButtonWithColors(
    double myWidth, // Width of the button
    double myHeight, // Height of the button
    Color mainColor, // Normal button color
    Color afterPressedColor // Color when the button is pressed
    ) {
  return ButtonStyle(
    // Background color changes depending on the button state
    backgroundColor: MaterialStateProperty.resolveWith<Color>(
            (Set<MaterialState> states) {
          if (states.contains(MaterialState.pressed)) {
            // Use pressed color when button is being pressed
            return afterPressedColor;
          } else if (states.contains(MaterialState.disabled)) {
            // You could optionally change the disabled color if needed
            return mainColor;
          }
          // Default color
          return mainColor;
        }),

    // Rounded corners
    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
    ),

    // Fixed size for consistent layout
    fixedSize: MaterialStateProperty.all(Size(myWidth, myHeight)),
  );
}
