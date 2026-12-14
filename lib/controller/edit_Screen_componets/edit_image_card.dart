import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/themes.dart';
import 'package:medicare/bloc/doctor_form/doctor_form_cubit.dart';

///--------------------------------------------------------------
/// Widget to edit/select a doctor's image/icon.
class EditImageCard extends StatefulWidget {
  String imagePath; // Currently selected image path

  EditImageCard({
    required this.imagePath,
    Key? key,
  }) : super(key: key);

  @override
  State<EditImageCard> createState() => _EditImageCardState();
}

/// Tracks whether the ExpansionTile is open
bool nameExpansionTileState = false;

class _EditImageCardState extends State<EditImageCard> {
  /// Builds a selectable image button
  Widget gestureDetectorForImage(String imagePath) {
    return GestureDetector(
      child: Image(
        image: AssetImage(imagePath),
        height: 50,
        width: 50,
      ),
      onTap: () {
        // Update the selected image path and the form
        setState(() {
          widget.imagePath = imagePath;
          context.read<DoctorFormCubit>().setImage(imagePath);
        });
      },
    );
  }

  @override
  void initState() {
    super.initState();
    // Initially collapsed
    nameExpansionTileState = false;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Card(
        elevation: 5,
        child: ExpansionTile(
          // Toggle expansion state
          onExpansionChanged: (bool expanded) {
            setState(() {
              nameExpansionTileState = expanded;
            });
          },
          title: Row(
            children: [
              // Currently selected doctor's image
              Image(
                image: AssetImage(widget.imagePath),
                height: 45,
                width: 45,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: Text(
                  'My doctor\'s icon',
                  style: TextStyle(
                    color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          children: <Widget>[
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: Column(
                children: <Widget>[
                  const Text('Change icon', style: TextStyle(fontSize: 18)),

                  // First row of selectable icons
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        gestureDetectorForImage('assets/images/doctorImages/docIcon1.png'),
                        gestureDetectorForImage('assets/images/doctorImages/docIcon2.png'),
                        gestureDetectorForImage('assets/images/doctorImages/docIcon3.png'),
                      ],
                    ),
                  ),

                  // Second row of selectable icons
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        gestureDetectorForImage('assets/images/doctorImages/docIcon4.png'),
                        gestureDetectorForImage('assets/images/doctorImages/docIcon5.png'),
                        gestureDetectorForImage('assets/images/doctorImages/docIcon6.png'),
                      ],
                    ),
                  ),

                  // Third row of selectable icons
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        gestureDetectorForImage('assets/images/doctorImages/docIcon7.png'),
                        gestureDetectorForImage('assets/images/doctorImages/docIcon8.png'),
                        gestureDetectorForImage('assets/images/def_user.png'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
