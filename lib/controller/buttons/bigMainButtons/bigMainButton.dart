import 'package:flutter/material.dart';
import 'package:medicare/constants/constantTexts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../theme/themes.dart';

/// A reusable elevated button with rounded corners and theme-aware colors.
/// Can be used throughout the app for consistent styling.
class CustomElevatedButton extends StatelessWidget {
  /// Callback executed when the button is pressed
  final VoidCallback onPressed;

  /// Text displayed on the button
  final String buttonText;

  /// Width of the button
  final double width;

  /// Height of the button
  final double height;

  const CustomElevatedButton({
    Key? key,
    required this.onPressed,
    required this.buttonText,
    this.width = 305,
    this.height = 55,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Access the theme provider to adjust button colors for dark/light mode
    final themeProvider = context.watch<ThemeCubit>().state;

    // Determine the main button color based on the current theme
    final buttonColor =
    getModifiedColor(themeProvider.themeMode == ThemeMode.dark);

    return ElevatedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        // Handles different button states: pressed and disabled
        backgroundColor: MaterialStateProperty.resolveWith<Color>(
                (Set<MaterialState> states) {
              if (states.contains(MaterialState.pressed)) {
                return buttonColor.withOpacity(0.8); // Slightly dim when pressed
              } else if (states.contains(MaterialState.disabled)) {
                return Colors.grey; // Disabled state
              }
              return buttonColor; // Normal state
            }),
        // Rounded corners for a modern look
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        // Fixed size ensures consistent dimensions across different screens
        fixedSize: MaterialStateProperty.all(Size(width, height)),
      ),
      // The button text styled according to theme
      child: Text(
        buttonText,
        style: kTextForMainScreens(
            buttonTheme(themeProvider.themeMode == ThemeMode.dark)),
      ),
    );
  }
}
