import 'package:flutter/material.dart';
import '../../theme/themes.dart';

/// A dialog that displays a grid of selectable images.
/// Returns the selected image path when tapped.
class ImageDialog extends StatelessWidget {
  const ImageDialog({
    super.key,
    required this.themeProvider,
    required this.intValue, // Determines which set of images to show
  });

  final ThemeState themeProvider;
  final int intValue;

  @override
  Widget build(BuildContext context) {
    // Generate the list of image paths based on the provided intValue
    List<String> imageList(int value) {
      if (value == 1) {
        return [
          for (var i = 1; i <= 15; i++) 'assets/images/userImages/user$i.png',
          'assets/images/def_user.png', // Default user image
        ];
      } else if (value == 2) {
        return [
          for (var i = 1; i <= 8; i++) 'assets/images/doctorImages/docIcon$i.png',
          'assets/images/def_user.png', // Default doctor image
        ];
      }
      return [];
    }

    // Widget for each image in the grid
    Widget imageWidget(String imagePath) {
      return GestureDetector(
        onTap: () => Navigator.pop(context, imagePath),
        child: Image.asset(
          imagePath,
          height: 50,
          width: 50,
        ),
      );
    }

    return SimpleDialog(
      shape: BeveledRectangleBorder(borderRadius: BorderRadius.circular(14)),
      contentPadding: const EdgeInsets.all(0),
      children: [
        Container(
          height: MediaQuery.of(context).size.height * 0.35,
          width: MediaQuery.of(context).size.width * 0.40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: greyBlackColor(themeProvider.themeMode == ThemeMode.dark),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: GridView.count(
              crossAxisCount: 3, // 3 images per row
              childAspectRatio: 1, // Square aspect ratio
              padding: const EdgeInsets.all(8.0),
              mainAxisSpacing: 8.0,
              crossAxisSpacing: 8.0,
              children: imageList(intValue).map(imageWidget).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
