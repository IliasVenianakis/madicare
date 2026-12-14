import 'package:flutter/material.dart';
import 'package:medicare/constants/constantTexts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/themes.dart';

///--------------------------------------------------------------
/// This widget draws a custom header section for pages in the app.
/// It uses multiple overlapping clipped containers to create
/// a wavy layered gradient effect with a centered text title.
class HeaderWidget extends StatefulWidget {
  final double height; // Height of the header
  final String myHeader; // Main header text
  final String mySmallHeader; // Sub-header text

  const HeaderWidget({
    required this.height,
    required this.mySmallHeader,
    required this.myHeader,
    Key? key,
  }) : super(key: key);

  @override
  _HeaderWidgetState createState() => _HeaderWidgetState(height);
}

class _HeaderWidgetState extends State<HeaderWidget> {
  double height;

  _HeaderWidgetState(this.height);

  @override
  Widget build(BuildContext context) {
    // Use the theme provider to adapt to light/dark mode
    final themeProvider = context.watch<ThemeCubit>().state;

    final primaryColor = themeProvider.themeMode == ThemeMode.dark
        ? darkThemeData(context).colorScheme.primary
        : lightThemeData(context).colorScheme.primary;

    double width = MediaQuery.of(context).size.width;

    return Stack(
      children: [
        // First wavy layer (back-most)
        ClipPath(
          clipper: ShapeClipper([
            Offset(width / 5, height),
            Offset(width / 10 * 5, height - 60),
            Offset(width / 5 * 4, height + 20),
            Offset(width, height - 18)
          ]),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryColor.withOpacity(0.4), primaryColor.withOpacity(0.4)],
                begin: const FractionalOffset(0.0, 0.0),
                end: const FractionalOffset(1.0, 0.0),
              ),
            ),
          ),
        ),
        // Second wavy layer (middle)
        ClipPath(
          clipper: ShapeClipper([
            Offset(width / 3, height + 20),
            Offset(width / 10 * 8, height - 60),
            Offset(width / 5 * 4, height - 60),
            Offset(width, height - 20)
          ]),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryColor.withOpacity(0.4), primaryColor.withOpacity(0.4)],
                begin: const FractionalOffset(0.0, 0.0),
                end: const FractionalOffset(1.0, 0.0),
              ),
            ),
          ),
        ),
        // Third wavy layer (front-most)
        ClipPath(
          clipper: ShapeClipper([
            Offset(width / 5, height),
            Offset(width / 2, height - 40),
            Offset(width / 5 * 4, height - 80),
            Offset(width, height - 20)
          ]),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryColor.withOpacity(0.4), primaryColor.withOpacity(0.4)],
                begin: const FractionalOffset(0.0, 0.0),
                end: const FractionalOffset(1.0, 0.0),
              ),
            ),
          ),
        ),
        // Centered text on top of the waves
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.myHeader, style: kHeadingTextStyle),
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Text(widget.mySmallHeader, style: kWhiteTextStyle),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

///--------------------------------------------------------------
/// Custom clipper that draws a quadratic Bezier curve using four offsets.
class ShapeClipper extends CustomClipper<Path> {
  final List<Offset> _offsets;

  ShapeClipper(this._offsets);

  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0.0, size.height - 20);

    // Draw two quadratic Bezier curves using provided offsets
    path.quadraticBezierTo(_offsets[0].dx, _offsets[0].dy, _offsets[1].dx, _offsets[1].dy);
    path.quadraticBezierTo(_offsets[2].dx, _offsets[2].dy, _offsets[3].dx, _offsets[3].dy);

    path.lineTo(size.width, 0.0); // Close the path to top-right
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
