import 'package:flutter/material.dart';

/// Custom AppBar widget that displays the user's image, name, and a logo
class CustomAppBar extends AppBar {
  /// Background color of the AppBar
  final Color color;

  /// Text color for the user's name
  final Color textColor;

  /// BuildContext used for sizing images relative to screen
  final BuildContext context;

  /// Signed-in user's name and picture (from the AuthBloc).
  final String userName;
  final String imagePath;

  /// Called when the user's picture or name is tapped.
  final VoidCallback? onProfileTap;

  CustomAppBar({
    super.key,
    required this.color,
    required this.textColor,
    required this.context,
    required this.userName,
    required this.imagePath,
    this.onProfileTap,
  }) : super(
    elevation: 3,
    // Slight shadow for AppBar
    backgroundColor: color,
    // Set AppBar background
    toolbarHeight: 65,
    // Fixed height of AppBar
    automaticallyImplyLeading: false,
    // Remove default back button
    title: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      // Space between left and right
      children: <Widget>[
        // Left side: user image + username (tap -> edit profile)
        GestureDetector(
          onTap: onProfileTap,
          behavior: HitTestBehavior.opaque,
          child: Row(
          children: [
            // User profile image
            Image(
              width: MediaQuery
                  .of(context)
                  .size
                  .width * 0.13, // Responsive width
              height: MediaQuery
                  .of(context)
                  .size
                  .height * 0.13, // Responsive height
              image: AssetImage(imagePath), // Current user's image
            ),
            // Username text
            Padding(
              padding: EdgeInsets.only(
                  left: MediaQuery
                      .of(context)
                      .size
                      .width * 0.1), // Space between image and text
              child: Text(
                userName,
                style: TextStyle(
                  fontFamily: 'RobotoSlab',
                  color: textColor, // Theme-aware text color
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          ),
        ),
        // Right side: logo image
        Image(
          width: MediaQuery
              .of(context)
              .size
              .width * 0.17,
          height: MediaQuery
              .of(context)
              .size
              .height * 0.17,
          color: textColor, // Logo color adapts to theme
          image: const AssetImage(
            'assets/images/logo.png',
          ),
        ),
      ],
    ),
  );
}