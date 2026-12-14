import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicare/controller/appBar/mainAppBar.dart';
import 'package:medicare/controller/theme/themes.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/navigation/navigation_cubit.dart';
import '../controller/models/simpleNavigator.dart';
import '../data/models/user_profile.dart';
import 'helperScreensOfTheMain/editProfile_screen.dart';
import 'main_screens_containers/doctor_screen.dart';
import 'main_screens_containers/main_screen.dart';
import 'main_screens_containers/medicine_screen.dart';
import 'main_screens_containers/settings_screen.dart';

/// Skeleton of the signed-in app: app bar, bottom navigation and the
/// selected tab. The tab comes from [NavigationCubit], so other screens and
/// notifications can switch it without pushing a new copy of this screen.
class MainScreenHolder extends StatelessWidget {
  const MainScreenHolder({super.key});

  static const String id = 'MyMainScreen';

  Widget _tab(int index) {
    switch (index) {
      case NavigationCubit.doctors:
        return const DoctorScreen();
      case NavigationCubit.medicines:
        return const MedicineScreen();
      case NavigationCubit.settings:
        return const SettingsScreen();
      default:
        return const MainScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>().state;
    final user = context.select((AuthBloc b) => b.state.user);
    final index = context.watch<NavigationCubit>().state;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        textColor: blackGrayColor(theme.isDark),
        color: lightBlueDarkBlue(theme.isDark),
        context: context,
        userName: user?.userName ?? '',
        imagePath: user?.imagePath ?? UserProfile.defaultImage,
        onProfileTap: () =>
            navigateToScreen(context, (_) => EditProfileScreen()),
      ),
      body: _tab(index),
      bottomNavigationBar: BottomNavigationBar(
        onTap: context.read<NavigationCubit>().select,
        currentIndex: index,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'HOME'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'DOCTOR'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'MEDICINES'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'SETTINGS'),
        ],
      ),
    );
  }
}
