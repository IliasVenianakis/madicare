import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../theme/themes.dart';

/// A selectable button that changes appearance based on a [check] state.
class SelectedButton extends StatelessWidget {
  final String text; // Button text
  final VoidCallback onPressed; // Callback when tapped
  final bool check; // If true, highlights the button

  const SelectedButton({
    required this.text,
    required this.onPressed,
    required this.check,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    // Background color when selected, depends on theme
    final backGroundColor = fillColorOfTheSelectDayScreen(
        themeProvider.themeMode == ThemeMode.dark);

    return GestureDetector(
      onTap: onPressed, // Trigger the passed callback
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15), // Rounded corners
        child: Container(
          decoration: BoxDecoration(
            color: check ? backGroundColor : Colors.transparent, // Highlight when checked
            border: const Border(
              bottom: BorderSide(
                color: Colors.grey,
                width: 1.0, // Bottom divider line
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(width: 16.0), // Left padding for text
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 16.0,
                    color: themeProvider.themeMode == ThemeMode.dark
                        ? check
                        ? Colors.grey.shade300 // Highlight text in dark mode when selected
                        : Colors.white
                        : check
                        ? Colors.white // Highlight text in light mode when selected
                        : Colors.black,
                    fontWeight: check ? FontWeight.bold : FontWeight.normal, // Bold when selected
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
