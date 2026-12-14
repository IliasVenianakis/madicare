
import 'package:flutter/material.dart';
import '../../bloc/auth/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../constants/constantTexts.dart';
import '../../controller/buttons/bigMainButtons/button_with_custom_colors_size.dart';
import '../../controller/login_register/text_form_field_factory.dart';
import '../../controller/theme/themes.dart';

// ---------------------- Password Recovery Screen ----------------------
class PasswordRecovery extends StatefulWidget {
  const PasswordRecovery({Key? key}) : super(key: key);
  static const String id = 'PasswordRecovery';

  @override
  State<PasswordRecovery> createState() => _PasswordRecoveryState();
}

class _PasswordRecoveryState extends State<PasswordRecovery> {
  // Controller for the email input field
  final TextEditingController _mailController = TextEditingController();
  final _formkey = GlobalKey<FormState>();
  String email = '';

  @override
  void dispose() {
    // Dispose controller when widget is removed
    _mailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return Scaffold(
      resizeToAvoidBottomInset: false, // Prevent resize on keyboard open
      appBar: AppBar(
        // AppBar with back button and title
        title: const Text(
          'FORGOT PASSWORD',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context); // Go back to previous screen
          },
        ),
      ),
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              // ---------------------- Image Section ----------------------
              Padding(
                padding: const EdgeInsets.only(top: 30.0, bottom: 40),
                child: Image(
                  image: const AssetImage('assets/images/password.png'),
                  height: MediaQuery.of(context).size.height * 0.15,
                ),
              ),

              // ---------------------- Text Section ----------------------
              const Text(
                'Forgot Your \nPassword?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'RobotoSlab',
                ),
                textAlign: TextAlign.center,
              ),
              const Padding(
                padding: EdgeInsets.only(top: 12.0),
                child: Text(
                  'Dont worry, you can reset it.',
                  style: TextStyle(
                    fontFamily: 'RobotoSlab',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              // ---------------------- Email Input Field ----------------------
              Padding(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).size.height * 0.1,
                  left: 20,
                  right: 20,
                  bottom: MediaQuery.of(context).size.height * 0.18,
                ),
                child: Form(
                  key: _formkey,
                  child: CustomSimpleTextField.mail(
                    hintText: 'Enter Email',
                    controller: _mailController,
                    myIcon: const Icon(Icons.mail),
                    myLabel: 'Email',
                    myErrorText: 'Please enter Email',
                    onChanged: (p0) {
                    },
                  ),
                ),
              ),

              // ---------------------- Send Email Button ----------------------
              ElevatedButton(
                onPressed: () {
                  if (!_formkey.currentState!.validate()) return;
                  // The AuthBloc shows the result (sent / no user / offline).
                  context
                      .read<AuthBloc>()
                      .add(PasswordResetRequested(_mailController.text.trim()));
                },
                // Button styling
                style: customButtonWithColors(
                  305,
                  55,
                  getNotOpacitityStuntarColor(
                      themeProvider.themeMode == ThemeMode.dark),
                  themeProvider.themeMode == ThemeMode.dark
                      ? Colors.grey
                      : Colors.lightBlue,
                ),
                child: Text(
                  'Send Email',
                  style: kTextForMainScreens(Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
