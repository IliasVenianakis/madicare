import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicare/controller/headers/header_widget.dart';
import 'package:medicare/view/LogInOut/register.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../controller/buttons/bigMainButtons/bigMainButton.dart';
import '../../controller/login_register/text_form_field_factory.dart';
import '../../controller/models/simpleNavigator.dart';
import '../../controller/theme/themes.dart';
import 'password_recovery.dart';

// Main Login Screen widget
class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);
  static const String id = 'LoginScreen';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final TextEditingController _mailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final _formkey = GlobalKey<FormState>();

  final double _headerHeight = 250;

  @override
  void dispose() {
    // Dispose controllers when screen is removed
    _mailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return Scaffold(
      resizeToAvoidBottomInset: false, // Prevent resize on keyboard open

      body: SingleChildScrollView(
        child: Column(
          children: [
            // ---------------------- Header Section ----------------------
            SizedBox(
              height: _headerHeight,
              child: HeaderWidget(
                height: _headerHeight,
                myHeader: 'Login',
                mySmallHeader: 'Welcome back ! Login with your credentials',
              ),
            ),

            // ---------------------- Login Form ----------------------
            Padding(
              padding: const EdgeInsets.only(left: 12.0, right: 12, top: 20),
              child: Form(
                key: _formkey,
                child: Column(
                  children: [
                    // Email input field
                    CustomSimpleTextField.mail(
                      hintText: 'Enter Email',
                      controller: _mailController,
                      myIcon: const Icon(Icons.mail),
                      myLabel: 'Email',
                      myErrorText: 'Please enter Email',
                      onChanged: (_) {},
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.03,
                    ),

                    // Password input field
                    CustomSimpleTextField.password(
                      hintText: 'Enter password',
                      controller: _passwordController,
                      myIcon: const Icon(Icons.password),
                      myLabel: 'Password',
                      myErrorText: 'Please enter Password',
                      onChanged: (_) {},
                    ),

                    // Forgot password link
                    Padding(
                      padding: EdgeInsets.only(
                          top: 12.0,
                          left: MediaQuery.of(context).size.width * 0.5),
                      child: InkWell(
                        child: const Text('Forgot your password?',
                            style: TextStyle(color: Colors.grey)),
                        onTap: () {
                          navigateToScreen(
                              context, (context) => const PasswordRecovery());
                        },
                      ),
                    )
                  ],
                ),
              ),
            ),

            // ---------------------- Login Button & Register Link ----------------------
            Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).size.height * 0.23,
              ),
              child: Column(
                children: [
                  // Login button
                  CustomElevatedButton(
                    // Online: Firebase. Offline: the saved profile.
                    // On success the app switches to the main screen by
                    // itself (AuthBloc -> authenticated).
                    onPressed: () {
                      if (!_formkey.currentState!.validate()) return;
                      context.read<AuthBloc>().add(LoginRequested(
                          _mailController.text.trim(), _passwordController.text));
                    },
                    buttonText: 'Login',
                  ),

                  // Register link
                  Padding(
                    padding: const EdgeInsets.only(top: 18.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        RichText(
                            text: TextSpan(children: <TextSpan>[
                              TextSpan(
                                  text: 'Don\'t have an account? ',
                                  style: themeProvider.themeMode != ThemeMode.dark
                                      ? const TextStyle(color: Colors.black)
                                      : const TextStyle(color: Colors.white)),
                              TextSpan(
                                text: 'Create ',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color.fromARGB(255, 25, 129, 214)),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () => navigateToScreen(
                                      context, (context) => const RegisterScreen()),
                              ),
                              TextSpan(
                                  text: 'an account',
                                  style: themeProvider.themeMode != ThemeMode.dark
                                      ? const TextStyle(color: Colors.black)
                                      : const TextStyle(color: Colors.white)),
                            ])),
                      ],
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
