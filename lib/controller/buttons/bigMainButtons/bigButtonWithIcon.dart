import 'package:flutter/material.dart';
import 'package:medicare/constants/constantTexts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../theme/themes.dart';

/// A large button with a centered text and an icon aligned to the right.
/// Useful for main actions in the UI, with theme-aware styling.
class BigButtonWithIcon extends StatelessWidget {
  /// Callback for button press
  final VoidCallback? onPressed;

  /// The main label of the button
  final String buttonText;

  /// Button width
  final double width;

  /// Button height
  final double height;

  /// Icon displayed on the right side of the button
  final IconData myIcon;

  const BigButtonWithIcon({
    Key? key,
    required this.onPressed,
    required this.buttonText,
    required this.myIcon,
    this.width = 305,
    this.height = 55,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Access the theme provider to determine dark/light mode
    final themeProvider = context.watch<ThemeCubit>().state;

    // Determine button color based on the theme
    final buttonColor =
    getModifiedColor(themeProvider.themeMode == ThemeMode.dark);

    return ElevatedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        // Dynamic background color based on button state
        backgroundColor: MaterialStateProperty.resolveWith<Color>(
                (Set<MaterialState> states) {
              if (states.contains(MaterialState.pressed)) {
                return buttonColor.withOpacity(0.8); // Slightly dim when pressed
              } else if (states.contains(MaterialState.disabled)) {
                return Colors.grey; // Disabled state
              }
              return buttonColor; // Normal state
            }),
        // Rounded corners for modern look
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        // Fixed size for consistent layout
        fixedSize: MaterialStateProperty.all(Size(width, height)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Expanded ensures the text is centered while leaving space for the icon
          Expanded(
            child: Text(
              buttonText,
              textAlign: TextAlign.center,
              style: kTextForMainScreens(Colors.white),
            ),
          ),
          // Right-aligned icon
          Icon(
            myIcon,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}
