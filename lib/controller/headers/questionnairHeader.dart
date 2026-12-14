import 'package:flutter/material.dart';
import '../../constants/constantTexts.dart';

///--------------------------------------------------------------
/// A simple header widget for questionnaire pages.
/// Displays an icon/image on the left and a text title below it.
class QuestionnairHeader extends StatelessWidget {
  final String myText;       // The header text
  final String myImagePath;  // Path to the header image/icon

  const QuestionnairHeader({
    required this.myText,
    required this.myImagePath,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 16), // Top spacing

        // Display the image/icon aligned slightly to the left
        Align(
          alignment: const Alignment(-0.8, 0.0), // -0.8 X means slightly left of center
          child: Image(
            height: 45,
            width: 45,
            image: AssetImage(myImagePath),
          ),
        ),

        // Add padding and display the main header text below the icon
        Padding(
          padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 24),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              myText,
              style: kQuestionnairTextStyle, // Use predefined text style
            ),
          ),
        ),
      ],
    );
  }
}
