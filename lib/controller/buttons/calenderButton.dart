import 'dart:developer';
import 'package:flutter/material.dart';

/// A calendar button that can be disabled or active based on [calenderButtonBool].
/// Executes [onPressed] when tapped and logs some info.
class CalenderButton extends StatelessWidget {
  const CalenderButton({
    super.key,
    required this.calenderButtonText,
    required this.calenderButtonBool,
    required this.calenderButtonDayTime,
    required this.onPressed,
  });

  final bool calenderButtonBool; // Determines if the button is active
  final String calenderButtonText; // Text shown on the button
  final DateTime calenderButtonDayTime; // Reference date for logging
  final VoidCallback onPressed; // Callback when button is pressed

  @override
  Widget build(BuildContext context) {
    // If button is inactive, render a disabled TextButton
    if (!calenderButtonBool) {
      return TextButton(
        onPressed: null, // Disabled
        child: Text(
          calenderButtonText,
          style: const TextStyle(
            color: Colors.transparent, // Hides the text
          ),
        ),
      );
    }

    // Active button
    return TextButton(
      onPressed: () {
        // Logs for debugging
        log(DateTime.now().day.toString());
        if (DateTime.now().isAfter(calenderButtonDayTime)) {
          log('prin'); // For past dates
        } else {
          log('meta'); // For future dates
        }

        // Call the user-defined callback
        onPressed();
      },
      child: Text(
        calenderButtonText,
        style: const TextStyle(), // Default styling
      ),
    );
  }
}
