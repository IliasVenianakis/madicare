import 'package:flutter/material.dart';
import '../../../constants/constantTexts.dart';

/// A custom button widget with:
/// - An icon on the left
/// - Text in the middle
/// - Optional check mark on the right
/// Supports selection state toggling internally.
class CustomButtonWithIconOnTheLeft extends StatefulWidget {
  final Color color; // Text color
  final Color iconColor; // Left icon color
  final IconData? icon; // Left icon
  final String text; // Button text
  final VoidCallback? onTap; // Callback when tapped
  final bool myBool; // If true, shows check icon on the right

  CustomButtonWithIconOnTheLeft({
    required this.color,
    required this.icon,
    required this.text,
    required this.iconColor,
    this.onTap,
    required this.myBool,
  });

  @override
  State<CustomButtonWithIconOnTheLeft> createState() =>
      _CustomButtonWithIconOnTheLeftState();
}

class _CustomButtonWithIconOnTheLeftState
    extends State<CustomButtonWithIconOnTheLeft> {
  bool isSelected = false; // Internal selection state

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isSelected = !isSelected; // Toggle internal selection
        });
        if (widget.onTap != null) {
          widget.onTap!(); // Trigger external callback
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 8.0, bottom: 8), // Vertical spacing
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85, // Fixed width relative to screen
          height: 75,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.grey, // Bottom border color
                width: 1.0,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0), // Inner vertical padding
            child: Row(
              children: [
                Icon(
                  widget.icon,
                  color: widget.iconColor,
                  size: 40, // Left icon size
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20), // Space between icon and text
                    child: Text(
                      widget.text,
                      style: kTextForFifthScreen(widget.color), // Custom text style
                    ),
                  ),
                ),
                // Conditionally show check icon on the right
                widget.myBool
                    ? const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                )
                    : const Column(), // Empty placeholder if not selected
              ],
            ),
          ),
        ),
      ),
    );
  }
}
