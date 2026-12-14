import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicare/controller/appBar/secondAppBar.dart';

import '../../bloc/doctors/doctors_bloc.dart';
import '../../controller/cardsAndDialogsCreation/doctorsDialog/imageSelecterDialog.dart';
import '../../controller/models/simpleNavigator.dart';
import '../../controller/theme/themes.dart';
import '../../core/dates.dart';
import '../../data/models/doctor.dart';

/// Adds a new doctor. Saving goes to the [DoctorsBloc], which stores it
/// (local + Firestore) and updates the doctor-patient connection.
class DoctorEditScreen extends StatefulWidget {
  const DoctorEditScreen({Key? key}) : super(key: key);

  static const String id = 'DoctorEditScreen';

  @override
  State<DoctorEditScreen> createState() => _DoctorEditScreenState();
}

class _DoctorEditScreenState extends State<DoctorEditScreen> {
  // ---------------------------- TEXT FIELD BUILDER ----------------------------
  Widget buildTextFormField({
    required String labelText,
    required String hintText,
    required TextInputType keyboardType,
    required List<TextInputFormatter> inputFormatters,
    required TextEditingController myController,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: myController,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        labelStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        border: const UnderlineInputBorder(),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blue),
        ),
        filled: true,
      ),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
    );
  }

  // ---------------------------- CONTROLLERS & STATE ----------------------------
  String myImage = 'assets/images/def_user.png'; // Default doctor image
  final TextEditingController nameController = TextEditingController();
  final TextEditingController surnameController = TextEditingController();
  final TextEditingController specialtyController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController mailController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController streetController = TextEditingController();
  final TextEditingController streetNumberController = TextEditingController();
  final TextEditingController jobController = TextEditingController();

  @override
  void dispose() {
    // Dispose all controllers to free memory
    nameController.dispose();
    surnameController.dispose();
    specialtyController.dispose();
    phoneNumberController.dispose();
    mailController.dispose();
    cityController.dispose();
    postalCodeController.dispose();
    streetController.dispose();
    streetNumberController.dispose();
    jobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    backgroundColorScaffolt(themeProvider.themeMode == ThemeMode.dark);
    bool resizeToAvoidBottomInset = true;
    bool darkLight = themeProvider.isLightMode;
    double height = 0.015; // vertical spacing multiplier
    double wigth = 0.05; // horizontal spacing multiplier

    return Scaffold(
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: SecondCustomAppBar(
          secondMenuContext: context,
          myLabel: 'Add Doctor',
          myBool: darkLight),
      body: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.9,
          width: double.infinity,
          child: Column(
            children: [
              // ---------------------------- FORM CONTAINER ----------------------------
              Container(
                height: MediaQuery.of(context).size.height * 0.75,
                width: double.infinity,
                padding: const EdgeInsets.only(top: 0.0, left: 20, right: 20),
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      // ---------------------------- IMAGE PICKER ----------------------------
                      GestureDetector(
                        onTap: () async {
                          String? returnedValue =
                          await openDialog(themeProvider);
                          if (returnedValue != null) {
                            // Update selected image
                            log(returnedValue);
                            setState(() {
                              myImage = returnedValue;
                            });
                          } else {
                            log('No image selected');
                          }
                        },
                        child: Image(
                          image: AssetImage(myImage),
                          height: MediaQuery.of(context).size.height * 0.15,
                          width: MediaQuery.of(context).size.width * 0.15,
                        ),
                      ),

                      // ---------------------------- TEXT FIELDS ----------------------------
                      buildTextFormField(
                          labelText: 'Name',
                          hintText: 'Babis',
                          keyboardType: TextInputType.text,
                          inputFormatters: [],
                          myController: nameController),
                      SizedBox(height: MediaQuery.of(context).size.height * height),
                      buildTextFormField(
                          labelText: 'Surname',
                          hintText: 'Sougias',
                          keyboardType: TextInputType.text,
                          inputFormatters: [],
                          myController: surnameController),
                      SizedBox(height: MediaQuery.of(context).size.height * height),
                      buildTextFormField(
                          labelText: 'Medical Specialty',
                          hintText: 'Dentist',
                          keyboardType: TextInputType.text,
                          inputFormatters: [],
                          myController: jobController),
                      SizedBox(height: MediaQuery.of(context).size.height * height),
                      buildTextFormField(
                          labelText: 'Phone Number',
                          hintText: '6969696969',
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(10),
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          myController: phoneNumberController),
                      SizedBox(height: MediaQuery.of(context).size.height * height),
                      buildTextFormField(
                          labelText: 'Mail',
                          hintText: 'example@gmail.com',
                          keyboardType: TextInputType.emailAddress,
                          inputFormatters: [],
                          validator: (value) {
                            // Validate proper email format
                            if (value == null || value.isEmpty) {
                              return 'Please enter an email address';
                            } else if (!RegExp(
                                r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b')
                                .hasMatch(value)) {
                              return 'Please enter a valid email address';
                            }
                            return null;
                          },
                          myController: mailController),
                      SizedBox(height: MediaQuery.of(context).size.height * height),

                      // ---------------------------- CITY & POSTAL ----------------------------
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: buildTextFormField(
                              myController: cityController,
                              labelText: 'City',
                              hintText: 'Heraklion',
                              keyboardType: TextInputType.text,
                              inputFormatters: [],
                            ),
                          ),
                          SizedBox(width: MediaQuery.of(context).size.width * wigth),
                          Expanded(
                            flex: 1,
                            child: buildTextFormField(
                              myController: postalCodeController,
                              labelText: 'Postal Code',
                              hintText: '69099',
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(5),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: MediaQuery.of(context).size.height * height),

                      // ---------------------------- STREET & STREET NUMBER ----------------------------
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: buildTextFormField(
                              myController: streetController,
                              labelText: 'Street',
                              hintText: 'Gergeri',
                              keyboardType: TextInputType.text,
                              inputFormatters: [],
                            ),
                          ),
                          SizedBox(width: MediaQuery.of(context).size.width * wigth),
                          Expanded(
                            flex: 1,
                            child: buildTextFormField(
                              myController: streetNumberController,
                              labelText: 'Street Number',
                              hintText: '30',
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // ---------------------------- SAVE BUTTON ----------------------------
              ElevatedButton(
                onPressed: () async {
                  // ---------------------------- COLLECT FIELD VALUES ----------------------------
                  String name = nameController.text.trim();
                  String surname = surnameController.text.trim();
                  String job = jobController.text.trim();
                  String phoneNumber = phoneNumberController.text.trim();
                  String mail = mailController.text.trim();
                  String city = cityController.text.trim();
                  String postalCode = postalCodeController.text.trim();
                  String street = streetController.text.trim();
                  String streetNumber = streetNumberController.text.trim();

                  // ---------------------------- VALIDATION ----------------------------
                  if (name.isEmpty ||
                      surname.isEmpty ||
                      job.isEmpty ||
                      phoneNumber.isEmpty ||
                      mail.isEmpty ||
                      city.isEmpty ||
                      postalCode.isEmpty ||
                      street.isEmpty ||
                      streetNumber.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF3874EA),
                        content: Text(
                          "Please fill all the text fields",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 20.0),
                        ),
                      ),
                    );
                    return; // Stop execution if validation fails
                  }

                  final phone = int.tryParse(phoneNumber);
                  final postal = int.tryParse(postalCode);
                  final number = int.tryParse(streetNumber);
                  if (phone == null || postal == null || number == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      backgroundColor: Color(0xFF3874EA),
                      content: Text(
                        'Phone, postal code and street number must be numbers',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18.0),
                      ),
                    ));
                    return;
                  }

                  final bloc = context.read<DoctorsBloc>();
                  final doctor = Doctor(
                    id: await bloc.newId(),
                    owner: bloc.state.user,
                    name: name,
                    surname: surname,
                    job: job,
                    phoneNumber: phone,
                    mail: mail,
                    city: city,
                    postalCode: postal,
                    street: street,
                    streetNumber: number,
                    imagePath: myImage,
                    appointmentDate: kNoEndDate,
                  );
                  bloc.add(DoctorSaved(doctor));
                  if (!context.mounted) return;
                  navigatorToTheScreenHolder(context, 1);
                },
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.resolveWith<Color>(
                        (Set<MaterialState> states) {
                      if (states.contains(MaterialState.pressed)) {
                        return Colors.blue.withOpacity(0.8);
                      } else if (states.contains(MaterialState.disabled)) {
                        return Colors.grey;
                      }
                      return getNotOpacitityStuntarColor(
                          themeProvider.themeMode == ThemeMode.dark);
                    },
                  ),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  fixedSize: MaterialStateProperty.all(Size(305, 55)),
                ),
                child: Text(
                  'Create Doctor',
                  style: TextStyle(
                      fontSize: 16,
                      color: buttonTheme(
                          themeProvider.themeMode == ThemeMode.dark)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------- IMAGE PICKER DIALOG ----------------------------
  Future<String?> openDialog(ThemeState themeProvider) async {
    return await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return ImageDialog(
          themeProvider: themeProvider,
          intValue: 2,
        );
      },
    );
  }
}
