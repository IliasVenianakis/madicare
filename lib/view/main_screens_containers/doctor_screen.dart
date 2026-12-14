
import 'package:flutter/material.dart';
import '../../core/formatters.dart';
import 'package:medicare/constants/constantTexts.dart';
import 'package:medicare/controller/buttons/bigMainButtons/bigMainButton.dart';
import 'package:medicare/controller/models/mainCircularImage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../controller/models/simpleNavigator.dart';
import '../../controller/dialog.dart';
import '../../controller/theme/themes.dart';
import '../helperScreensOfTheMain/edit_Doctor_Screen.dart';
import '../helperScreensOfTheMain/update_doctor_screen.dart';
import 'package:medicare/bloc/doctors/doctors_bloc.dart';
import 'package:medicare/data/models/doctor.dart';
import 'package:medicare/core/dates.dart';

// Main Doctor Screen
class DoctorScreen extends StatelessWidget {
  const DoctorScreen({Key? key}) : super(key: key);
  static const String id = 'DoctorScreen';

  @override
  Widget build(BuildContext context) {
    return DoctorsFutureBuilder(themeProvider: context.watch<ThemeCubit>().state);
  }
}

// Shows the doctors from the DoctorsBloc
class DoctorsFutureBuilder extends StatefulWidget {
  const DoctorsFutureBuilder({super.key, required this.themeProvider});

  final ThemeState themeProvider;

  @override
  State<DoctorsFutureBuilder> createState() => _DoctorsFutureBuilderState();
}

class _DoctorsFutureBuilderState extends State<DoctorsFutureBuilder> {
  // Helper widget to show appointment information
  Widget appointment(DateTime dateTime) {
    if (isNoEndDate(dateTime)) {
      // Placeholder for "no appointment"
      return RichText(
        text: TextSpan(children: <TextSpan>[
          TextSpan(
              text: 'I dont have any appointment ',
              style: TextStyle(
                color: blackWhiteColor(
                  widget.themeProvider.themeMode == ThemeMode.dark,
                ),
              )),
        ]),
      );
    } else {
      // Display appointment date and time
      return RichText(
        text: TextSpan(children: <TextSpan>[
          TextSpan(
              text: 'I have appointment at: ',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: blackWhiteColor(
                    widget.themeProvider.themeMode == ThemeMode.dark),
              )),
          TextSpan(
              text:
              '${dateTime.toLocal().day}/${dateTime.toLocal().month}/${dateTime.toLocal().year} ${formatTime12(dateTime.toLocal())}',
              style: TextStyle(
                color: blackWhiteColor(
                    widget.themeProvider.themeMode == ThemeMode.dark),
              ))
        ]),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorsBloc, DoctorsState>(builder: (context, state) {
      if (state.status == DoctorsStatus.failure) {
        return Text(state.error ?? 'Could not read the doctors');
      }
      if (state.status != DoctorsStatus.ready) {
        return const Center(child: CircularProgressIndicator());
      }
      if (state.items.isEmpty) {
        return const SafeArea(child: NotDoctorsExists());
      }
      return columnWhenIHaveData(context, state.items);
    });
  }

  // Builds a column showing all doctors + "Add Doctor" button
  Column columnWhenIHaveData(
      BuildContext context, List<Doctor> items) {
    return Column(
      children: <Widget>[
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.62,
          width: double.infinity,
          child: SingleChildScrollView(
            child: Column(children: <Widget>[
              // Loop through all doctor items
              for (var item in items)
                Card(
                  elevation: 5,
                  child: ExpansionTile(
                    collapsedBackgroundColor: textFieldFillColorNoOpacity(
                        widget.themeProvider.themeMode == ThemeMode.dark),
                    backgroundColor: textFieldFillColorNoOpacity(
                        widget.themeProvider.themeMode == ThemeMode.dark),
                    title: GestureDetector(
                      // Navigate to update screen when tapped
                      onTap: () {
                        navigateToScreen(
                            context,
                                (context) => UpdateDoctorScreen(doctor: item));
                      },
                      child: upperCard(context, item),
                    ),
                    children: [downCard(context, item)], // Expandable details
                  ),
                ),
            ]),
          ),
        ),
        // Button to add new doctor
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: CustomElevatedButton(
            onPressed: () {
              navigateToScreen(context, (context) => const DoctorEditScreen());
            },
            buttonText: 'Add Doctor',
          ),
        ),
      ],
    );
  }

  // Bottom part of each doctor card (detailed info)
  Container downCard(BuildContext context, Doctor item) {
    return Container(
      color: textFieldFillColorNoOpacity(
          widget.themeProvider.themeMode == ThemeMode.dark),
      width: MediaQuery.of(context).size.width * 0.9,
      child: Padding(
        padding: const EdgeInsets.only(left: 55),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // City and postal code
              RichText(
                text: TextSpan(children: <TextSpan>[
                  TextSpan(
                      text: 'City: ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: blackWhiteColor(
                            widget.themeProvider.themeMode == ThemeMode.dark),
                      )),
                  TextSpan(
                      text: '${item.city}. ',
                      style: TextStyle(
                        color: blackWhiteColor(
                            widget.themeProvider.themeMode == ThemeMode.dark),
                      )),
                  TextSpan(
                      text: 'Postal Code: ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: blackWhiteColor(
                            widget.themeProvider.themeMode == ThemeMode.dark),
                      )),
                  TextSpan(
                      text: '${item.postalCode}',
                      style: TextStyle(
                        color: blackWhiteColor(
                            widget.themeProvider.themeMode == ThemeMode.dark),
                      ))
                ]),
              ),
              // Street and street number
              RichText(
                text: TextSpan(children: <TextSpan>[
                  TextSpan(
                      text: 'Street: ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: blackWhiteColor(
                            widget.themeProvider.themeMode == ThemeMode.dark),
                      )),
                  TextSpan(
                      text: '${item.street}. ',
                      style: TextStyle(
                        color: blackWhiteColor(
                            widget.themeProvider.themeMode == ThemeMode.dark),
                      )),
                  TextSpan(
                      text: 'Street Number: ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: blackWhiteColor(
                            widget.themeProvider.themeMode == ThemeMode.dark),
                      )),
                  TextSpan(
                      text: '${item.streetNumber}',
                      style: TextStyle(
                        color: blackWhiteColor(
                            widget.themeProvider.themeMode == ThemeMode.dark),
                      ))
                ]),
              ),
            ]),
      ),
    );
  }

  // Top part of each doctor card (summary info)
  Container upperCard(BuildContext context, Doctor item) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: textFieldFillColorNoOpacity(
          widget.themeProvider.themeMode == ThemeMode.dark,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Doctor image
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.12,
            child: Image(
              image: AssetImage(item.imagePath),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.60,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Job title
                  Text(
                    (item.job),
                    style: kTextForScreensVerians(
                      blackWhiteColor(
                        widget.themeProvider.themeMode == ThemeMode.dark,
                      ),
                    ),
                  ),
                  // Name
                  RichText(
                    text: TextSpan(children: <TextSpan>[
                      TextSpan(
                          text: 'Name: ',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: blackWhiteColor(
                              widget.themeProvider.themeMode == ThemeMode.dark,
                            ),
                          )),
                      TextSpan(
                          text: '${item.name} ${item.surname}',
                          style: TextStyle(
                            color: blackWhiteColor(
                              widget.themeProvider.themeMode == ThemeMode.dark,
                            ),
                          ))
                    ]),
                  ),
                  // Phone
                  RichText(
                    text: TextSpan(children: <TextSpan>[
                      TextSpan(
                          text: 'phone: ',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: blackWhiteColor(
                                widget.themeProvider.themeMode ==
                                    ThemeMode.dark),
                          )),
                      TextSpan(
                          text: '${item.phoneNumber}',
                          style: TextStyle(
                            color: blackWhiteColor(
                                widget.themeProvider.themeMode ==
                                    ThemeMode.dark),
                          ))
                    ]),
                  ),
                  // Email
                  RichText(
                    text: TextSpan(children: <TextSpan>[
                      TextSpan(
                          text: 'mail: ',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: blackWhiteColor(
                                widget.themeProvider.themeMode ==
                                    ThemeMode.dark),
                          )),
                      TextSpan(
                          text: item.mail,
                          style: TextStyle(
                            color: blackWhiteColor(
                                widget.themeProvider.themeMode ==
                                    ThemeMode.dark),
                          ))
                    ]),
                  ),
                  // Appointment info
                  appointment(item.appointmentDate),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Widget displayed if no doctors exist
class NotDoctorsExists extends StatelessWidget {
  const NotDoctorsExists({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return Column(
      children: <Widget>[
        // Main image
        Center(
          child: MainOpenImage(imageName: 'assets/images/mainDocImage.png'),
        ),
        // Instruction text
        Text(
          'You are welcome to add your personal doctor.',
          textAlign: TextAlign.center,
          style: kTextForMainScreens(
              blackWhiteColor(themeProvider.themeMode == ThemeMode.dark)),
        ),
        // Button to add doctor
        Padding(
          padding: const EdgeInsets.only(top: 216.0),
          child: CustomElevatedButton(
            onPressed: () {
              navigateToScreen(
                  context,
                      (context) => const DoctorEditScreen());
            },
            buttonText: 'Add Doctor',
          ),
        ),
      ],
    );
  }
}

// Helper function to open a notification dialog
Future<void> openDialogNotification({required BuildContext context}) async {
  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return NotificationDialog();
    },
  );
}
