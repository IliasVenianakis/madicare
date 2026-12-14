import 'package:flutter/material.dart';

import '../theme/themes.dart';

/// Custom AppBar used in secondary screens, with cancel button, label, and logo
class SecondCustomAppBar extends AppBar {
  /// Context passed from the screen that creates this AppBar
  final BuildContext secondMenuContext;

  /// Label/title of the AppBar
  final String myLabel;

  /// Boolean to decide theme/light or dark styling
  final bool myBool;

  SecondCustomAppBar({
    super.key,
    required this.secondMenuContext,
    required this.myLabel,
    required this.myBool,
  }) : super(
    elevation: 0,
    // Flat AppBar, no shadow
    toolbarHeight: 65,
    // Fixed height
    automaticallyImplyLeading: false,
    // No default back button
    backgroundColor: lightBlueDarkBlue(myBool),
    // Theme-aware background
    title: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      // Space between cancel, label, and logo
      children: <Widget>[
        // Left: Cancel button
        GestureDetector(
          onTap: () {
            Navigator.pop(secondMenuContext); // Navigate back
          },
          child: Icon(
            Icons.cancel,
            color: blackWhiteColor(myBool), // Theme-aware color
          ),
        ),
        // Center: Label text
        Text(
          myLabel,
          style: TextStyle(
            fontFamily: 'RobotoSlab',
            color: blackWhiteColor(myBool), // Theme-aware text
            fontSize: 28,
            fontWeight: FontWeight.w500,
          ),
        ),
        // Right: Logo button
        GestureDetector(
          onTap: () {
            // Back to the main screen (the one already on the stack)
            Navigator.of(secondMenuContext).popUntil((route) => route.isFirst);
          },
          child: Image(
            width: MediaQuery
                .of(secondMenuContext)
                .size
                .width * 0.15, // Responsive width
            height: MediaQuery
                .of(secondMenuContext)
                .size
                .height * 0.15, // Responsive height
            color: blackWhiteColor(myBool), // Theme-aware logo color
            image: const AssetImage(
              'assets/images/logo.png',
            ),
          ),
        ),
      ],
    ),
  );
}