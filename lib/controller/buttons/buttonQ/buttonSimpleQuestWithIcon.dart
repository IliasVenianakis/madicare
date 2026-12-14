import 'package:flutter/material.dart';
import 'package:medicare/controller/theme/themes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A simple custom button with a trailing icon/image.
/// Uses GestureDetector for tap handling instead of a standard button.
class ButtonSimpleQuestWithIcon extends StatelessWidget {
  final String text; // Text to display
  final VoidCallback onPressed; // Callback for tap
  final String myImagePath; // Path to the icon/image to display on the right

  const ButtonSimpleQuestWithIcon({
    required this.text,
    required this.onPressed,
    required this.myImagePath,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return GestureDetector(
      onTap: onPressed, // Executes the callback when tapped
      child: Padding(
        padding: const EdgeInsets.only(top: 4.0, bottom: 8), // Vertical spacing
        child: Container(
          width: double.infinity, // Fill the available width
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.grey, // Bottom border color
                width: 1.0, // Thickness
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0), // Inner vertical padding
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween, // Text left, icon right
              children: [
                Text(
                  text,
                  style: const TextStyle(
                    decoration: TextDecoration.none, // Ensure no text decoration
                  ),
                ),
                Image(
                  color: blackWhiteColor(
                      themeProvider.themeMode == ThemeMode.dark), // Adjust color for dark/light mode
                  image: AssetImage(myImagePath),
                  height: 30,
                  width: 30,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
