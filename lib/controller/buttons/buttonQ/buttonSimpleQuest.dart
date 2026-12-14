import 'package:flutter/material.dart';

/// A simple custom button styled as a list item with a bottom border.
/// Uses GestureDetector for tap handling instead of a standard button.
class ButtonSimpleQuest extends StatelessWidget {
  final String text; // Text to display on the button
  final VoidCallback onPressed; // Callback to trigger when tapped

  const ButtonSimpleQuest({required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed, // Executes the callback when tapped
      child: Padding(
        padding: const EdgeInsets.only(top: 15.0, bottom: 15), // Vertical spacing around the button
        child: Container(
          width: double.infinity, // Fill the available width
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.grey, // Bottom border color
                width: 1.0, // Bottom border thickness
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0), // Inner padding for the text
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start, // Align text to start
              children: [
                Text(
                  text,
                  style: const TextStyle(
                    decoration: TextDecoration.none, // Ensure no text decoration
                  ),
                ),
                // Optional spacing or additional widgets could go here
              ],
            ),
          ),
        ),
      ),
    );
  }
}
