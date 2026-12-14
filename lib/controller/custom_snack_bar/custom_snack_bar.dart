import 'package:flutter/material.dart';

//A simple helper to show snack bars with custom colors and text.

class CustomSnackBar {
  static void show({
    required BuildContext context,
    required Color backgroundColor,
    required Color textColor,
    required String message,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: backgroundColor,
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20.0,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
