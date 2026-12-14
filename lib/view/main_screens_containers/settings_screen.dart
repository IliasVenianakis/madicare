import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicare/constants/constantTexts.dart';
import 'package:medicare/controller/models/simpleNavigator.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/sync/sync_cubit.dart';
import '../../controller/theme/change_theme_button.dart';
import '../../controller/theme/themes.dart';
import '../helperScreensOfTheMain/editProfile_screen.dart';

// Main Settings Screen widget
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);
  static const String id = 'SettingsScreen';

  /// Asks for the password (Firebase needs a recent sign-in to delete an
  /// account) and then deletes everything.
  Future<void> _confirmDelete(BuildContext context) async {
    final controller = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('All your medicines, doctors and your account will be '
                'deleted permanently. Enter your password to confirm.'),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text),
              child: const Text('Delete')),
        ],
      ),
    );
    controller.dispose();
    if (password == null || password.isEmpty || !context.mounted) return;
    context.read<AuthBloc>().add(AccountDeletionRequested(password));
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          // ---------------------- Light/Dark Theme Switch ----------------------
          Padding(
            padding: EdgeInsets.only(
              top: 20,
              left: MediaQuery.of(context).size.width * 0.1,
              right: MediaQuery.of(context).size.width * 0.1,
            ),
            child: Material(
              elevation: 5, // shadow for the button
              borderRadius: BorderRadius.circular(2),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.07,
                width: MediaQuery.of(context).size.width * 0.8,
                color: getModifiedColor(themeProvider.isLightMode),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: Text(
                        'Light setting',
                        style: kTextForFifthScreen(Colors.white),
                      ),
                    ),
                    // Custom widget to toggle theme
                    const ChangeThemeButtonWidget(),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ---------------------- Logout Button ----------------------
          notCercularCustomButton(
            themeProvider: themeProvider,
            context: context,
            title: 'Logout',
            // Cancels the reminders, forgets the session; the app then
            // shows the login screen by itself (AuthBloc state).
            onPressed: () =>
                context.read<AuthBloc>().add(const LogoutRequested()),
          ),
          const SizedBox(height: 20),

          // ---------------------- Edit Profile Button ----------------------
          notCercularCustomButton(
            themeProvider: themeProvider,
            context: context,
            title: 'Edit Profile',
            onPressed: () async {
              navigateToScreen(context, (context) => EditProfileScreen());
            },
          ),
          const SizedBox(height: 20),

          // ---------------------- Delete Profile Button ----------------------
          notCercularCustomButton(
            themeProvider: themeProvider,
            context: context,
            title: 'Delete Profile',
            onPressed: () => _confirmDelete(context),
          ),
          const SizedBox(height: 20),

          // ---------------------- Restore Data from Cloud Button ----------------------
          notCercularCustomButton(
            themeProvider: themeProvider,
            context: context,
            title: 'Restore from cloud',
            // Two-way sync: pushes local changes, downloads the rest and
            // re-creates the reminders.
            onPressed: () =>
                context.read<SyncCubit>().syncNow(userRequested: true),
          ),
        ],
      ),
    );
  }

  // ---------------------- Custom Elevated Button ----------------------
  ElevatedButton notCercularCustomButton(
      {required ThemeState themeProvider,
        required BuildContext context,
        required String title,
        required VoidCallback onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.resolveWith<Color>(
                (Set<MaterialState> states) {
              if (states.contains(MaterialState.pressed)) {
                return themeProvider.isLightMode ? Colors.grey : Colors.lightBlue;
              } else if (states.contains(MaterialState.disabled)) {
                return Colors.green;
              }
              return getModifiedColor(themeProvider.isLightMode);
            }),
        elevation: MaterialStateProperty.all(5),
        minimumSize: MaterialStateProperty.all(Size(
          MediaQuery.of(context).size.width * 0.8,
          MediaQuery.of(context).size.height * 0.07,
        )),
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: kTextForMainScreens(Colors.white),
      ),
    );
  }
}
