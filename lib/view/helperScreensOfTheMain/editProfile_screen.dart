import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medicare/controller/appBar/secondAppBar.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../controller/buttons/bigMainButtons/bigMainButton.dart';
import '../../controller/cardsAndDialogsCreation/doctorsDialog/imageSelecterDialog.dart';
import '../../controller/models/simpleNavigator.dart';
import '../../controller/theme/themes.dart';
import '../../data/models/user_profile.dart';

// ---------------------------- GENDER OPTIONS ----------------------------
// Static class for gender selection
class GenderOptions {
  static List<String> options = [
    'Male',
    'Female',
    'None',
  ];
  static List<String> get values => options;
}

// ---------------------------- MAIN SCREEN ----------------------------
class EditProfileScreen extends StatefulWidget {
  EditProfileScreen({Key? key}) : super(key: key);
  static const String id = 'EditProfileScreen';

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // ---------------------------- CONTROLLERS & VARIABLES ----------------------------
  late TextEditingController _userNameController;
  late TextEditingController _dateController;
  late TextEditingController _nameController;
  late TextEditingController _surnameController;

  late String myImage; // Holds selected profile image path
  late String selectedGender; // Holds selected gender


  // ---------------------------- LIFECYCLE METHODS ----------------------------
  @override
  void initState() {
    super.initState();

    // Initialize controllers with current user data
    final user = context.read<AuthBloc>().state.user ??
        UserProfile(email: '', birthday: DateTime(2000));
    _userNameController = TextEditingController(text: user.userName);
    _dateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(user.birthday),
    );
    _nameController = TextEditingController(text: user.name);
    _surnameController = TextEditingController(text: user.surname);

    // Set gender with fallback to "None"
    selectedGender = user.gender.isNotEmpty
        ? user.gender
        : GenderOptions.options[2];

    // Set initial profile image
    myImage = user.imagePath;
  }

  @override
  void dispose() {
    // Dispose controllers to free resources
    _userNameController.dispose();
    _surnameController.dispose();
    _nameController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<String?> openDialog(ThemeState themeProvider) async {
    // Opens image picker dialog
    return await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return ImageDialog(
          themeProvider: themeProvider,
          intValue: 1,
        );
      },
    );
  }

  // ---------------------------- BUILD METHOD ----------------------------
  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;
    bool darkLight = themeProvider.isLightMode;

    double top = 16, left = 16, right = 16;

    return Scaffold(
      resizeToAvoidBottomInset: false, // Prevents UI shift when keyboard opens
      appBar: SecondCustomAppBar(
        myBool: darkLight,
        secondMenuContext: context,
        myLabel: 'Edit Profile',
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ---------------------------- PROFILE IMAGE ----------------------------
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: GestureDetector(
                  onTap: () async {
                    String? returnedValue = await openDialog(themeProvider);
                    if (returnedValue != null) {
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
                    height: 70,
                    width: 70,
                  ),
                ),
              ),

              // ---------------------------- USERNAME ----------------------------
              Padding(
                padding: EdgeInsets.only(top: top, left: left, right: right),
                child: TextField(
                  controller: _userNameController,
                  decoration: const InputDecoration(
                    labelText: 'User Name',
                    suffixIcon: Icon(Icons.person),
                  ),
                  keyboardType: TextInputType.name,
                ),
              ),

              // ---------------------------- NAME ----------------------------
              Padding(
                padding: EdgeInsets.only(top: top, left: left, right: right),
                child: TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                  ),
                  keyboardType: TextInputType.name,
                ),
              ),

              // ---------------------------- SURNAME ----------------------------
              Padding(
                padding: EdgeInsets.only(top: top, left: left, right: right),
                child: TextField(
                  controller: _surnameController,
                  decoration: const InputDecoration(
                    labelText: 'Surname',
                  ),
                  keyboardType: TextInputType.name,
                ),
              ),

              // ---------------------------- BIRTHDAY ----------------------------
              Padding(
                padding: EdgeInsets.only(top: top, left: left, right: right),
                child: TextFormField(
                  readOnly: true, // Prevents typing manually
                  controller: _dateController,
                  decoration: const InputDecoration(
                    labelText: 'Birthday',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: () async {
                    DateTime? date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );
                    if (date != null) {
                      _dateController.text =
                          DateFormat('yyyy-MM-dd').format(date);
                    }
                  },
                ),
              ),

              // ---------------------------- GENDER ----------------------------
              Padding(
                padding: EdgeInsets.only(top: top, left: left, right: right),
                child: DropdownButtonFormField<String>(
                  value: selectedGender == null
                      ? GenderOptions.options.last
                      : GenderOptions.options.firstWhere(
                          (gender) => gender == selectedGender,
                      orElse: () => GenderOptions.options.first),
                  items: GenderOptions.options.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (String? value) {
                    setState(() {
                      selectedGender = value!;
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                  ),
                ),
              ),

              // ---------------------------- UPDATE BUTTON ----------------------------
              Padding(
                padding: EdgeInsets.only(
                    top: MediaQuery.of(context).size.height * 0.16),
                child: CustomElevatedButton(
                  onPressed: () {
                    final current = context.read<AuthBloc>().state.user;
                    if (current == null) return;
                    // Saved locally, uploaded when online (AuthBloc).
                    context.read<AuthBloc>().add(ProfileUpdated(current.copyWith(
                          gender: selectedGender,
                          imagePath: myImage,
                          userName: _userNameController.text,
                          name: _nameController.text,
                          surname: _surnameController.text,
                          birthday: DateTime.tryParse(_dateController.text) ??
                              current.birthday,
                        )));
                    navigatorToTheScreenHolder(context, 3);
                  },
                  buttonText: 'Update Profile',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
