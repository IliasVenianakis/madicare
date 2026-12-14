import 'package:flutter/material.dart';
import '../theme/themes.dart';

/// Custom AppBar for screens where you want an icon, title, and a color-customizable logo.
class ThirdAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Optional callback for the left-side icon tap
  final VoidCallback? onTap;

  /// Icon displayed on the left side
  final IconData myIcon;

  /// Title text displayed in the center (e.g., medicine name)
  final String? medicine;

  /// Optional color for the logo image
  final Color? imageColor;

  /// Theme boolean to switch background color (light/dark)
  final bool colorTheme;

  const ThirdAppBar({
    Key? key,
    this.onTap,
    required this.myIcon,
    required this.colorTheme,
    this.medicine = '',
    this.imageColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColorOfTheMedicinSearchScreens(colorTheme),
      // Theme-aware background color
      elevation: 0, // Flat AppBar
      automaticallyImplyLeading: false, // Remove default back button
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween, // Space left icon, center text, and right logo
        children: [
          // Left icon
          InkWell(
            onTap: onTap,
            child: Icon(myIcon, color: Colors.white),
          ),
          // Center title with horizontal scroll for long text
          Expanded(
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Text(
                    medicine!, // Medicine or title text
                    style: const TextStyle(color: Colors.white),
                    overflow: TextOverflow.visible,
                  ),
                ),
              ),
            ),
          ),
          // Right logo with optional color filter
          ColorFiltered(
            colorFilter: ColorFilter.mode(
              imageColor ?? Colors.transparent, // If no color provided, default is transparent
              BlendMode.srcIn,
            ),
            child: const Image(
              width: 60,
              height: 60,
              image: AssetImage('assets/images/logo.png'),
            ),
          ),
        ],
      ),
    );
  }

  /// Required for PreferredSizeWidget
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
