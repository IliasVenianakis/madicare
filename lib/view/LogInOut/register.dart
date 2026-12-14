import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:medicare/controller/models/simpleNavigator.dart';
import 'package:medicare/view/LogInOut/logIn.dart';
import 'package:medicare/controller/headers/header_widget.dart';
import 'package:medicare/controller/login_register/text_form_field_factory.dart';
import 'package:medicare/controller/theme/themes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../controller/buttons/bigMainButtons/bigMainButton.dart';
import 'password_recovery.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);
  static const String id = 'RegisterScreen';

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Variables for form input
  String email = "", password = "", userName = "", confirmpassword = "";

  // Controllers for input fields
  final TextEditingController _mailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _confirmpasswordController =
  TextEditingController();

  final _formkey = GlobalKey<FormState>();
  bool isSigningUp = false;
  final double _headerHeight = 250;

  @override
  void dispose() {
    // Dispose all controllers to free memory
    _mailController.dispose();
    _passwordController.dispose();
    _userController.dispose();
    _confirmpasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      // Registered: back to the login screen.
      listenWhen: (a, b) => a.registeredId != b.registeredId,
      listener: (context, _) => Navigator.of(context).popUntil((r) => r.isFirst),
      child: _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return Scaffold(
      resizeToAvoidBottomInset: true, // Adjust when keyboard opens
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ---------------------- Header Section ----------------------
            SizedBox(
              height: _headerHeight,
              child: HeaderWidget(
                height: _headerHeight,
                myHeader: 'Sign Up',
                mySmallHeader: 'You don\'t have an account? Sign up!',
              ),
            ),

            // ---------------------- Registration Form ----------------------
            Padding(
              padding: const EdgeInsets.only(left: 12.0, right: 12, top: 20),
              child: Form(
                key: _formkey,
                child: Column(
                  children: [
                    // Username input
                    CustomSimpleTextField(
                      hintText: 'Enter Username',
                      controller: _userController,
                      myIcon: const Icon(Icons.person),
                      myKeyboardType: TextInputType.name,
                      myLabel: 'Username',
                      myErrorText: 'Please enter Username',
                      onChanged: (_) {},
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.03),

                    // Email input
                    CustomSimpleTextField.mail(
                      hintText: 'Enter Email',
                      controller: _mailController,
                      myIcon: const Icon(Icons.mail),
                      myLabel: 'Email',
                      myErrorText: 'Please enter Email',
                      onChanged: (_) {},
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.03),

                    // Password input
                    CustomSimpleTextField.password(
                      hintText: 'Enter password',
                      controller: _passwordController,
                      myIcon: const Icon(Icons.password),
                      myLabel: 'Password',
                      myErrorText: 'Please enter Password',
                      onChanged: (_) {},
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.03),

                    // Confirm password input
                    CustomSimpleTextField.password(
                      hintText: 'Confirm password',
                      controller: _confirmpasswordController,
                      myIcon: const Icon(Icons.password),
                      myLabel: 'Confirm Password',
                      myErrorText: 'Please confirm Password',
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

            // ---------------------- Register Button ----------------------
            Padding(
              padding: EdgeInsets.only(
                  top: MediaQuery.of(context).size.height * 0.02),
              child: Column(
                children: [
                  CustomElevatedButton(
                    onPressed: () {
                      if (!_formkey.currentState!.validate()) return;
                      // Checks and messages are handled by the AuthBloc.
                      context.read<AuthBloc>().add(RegisterRequested(
                            email: _mailController.text.trim(),
                            userName: _userController.text.trim(),
                            password: _passwordController.text,
                            confirmPassword: _confirmpasswordController.text,
                          ));
                    },
                    buttonText: 'Register',
                  ),

                  // ---------------------- Navigation to Login ----------------------
                  Padding(
                    padding: const EdgeInsets.only(top: 18.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        RichText(
                          text: TextSpan(children: <TextSpan>[
                            TextSpan(
                                text: 'You already have an account? Then ',
                                style: themeProvider.themeMode != ThemeMode.dark
                                    ? const TextStyle(color: Colors.black)
                                    : const TextStyle(color: Colors.white)),
                            TextSpan(
                              text: 'Log in ',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(255, 25, 129, 214)),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => navigateToScreen(
                                    context, (context) => const LoginScreen()),
                            ),
                          ]),
                        ),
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
