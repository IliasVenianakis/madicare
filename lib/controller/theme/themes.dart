import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Current theme.
///
/// Note: `isLightMode` is true in DARK mode (name kept because many colour
/// helpers are called with it). Prefer `isDark`.
class ThemeState {
  const ThemeState(this.themeMode);

  final ThemeMode themeMode;

  bool get isDark => themeMode == ThemeMode.dark;

  bool get isLightMode => isDark;
}

/// Switches between light and dark theme and remembers the choice.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(const ThemeState(ThemeMode.system)) {
    _load();
  }

  static const _key = 'theme_dark';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final dark = prefs.getBool(_key);
    if (dark != null) emit(ThemeState(dark ? ThemeMode.dark : ThemeMode.light));
  }

  Future<void> toggleTheme(bool dark) async {
    emit(ThemeState(dark ? ThemeMode.dark : ThemeMode.light));
    (await SharedPreferences.getInstance()).setBool(_key, dark);
  }
}

/// Returns ThemeData for light mode
ThemeData lightThemeData(BuildContext context) {
  return ThemeData.light().copyWith(
    cardTheme: const CardThemeData(color: Colors.white),
    primaryColor: Colors.black,
    scaffoldBackgroundColor: const Color.fromARGB(255, 226, 224, 224),
    appBarTheme: const AppBarTheme(
        color: Color(0xFF51CCE7), centerTitle: false, elevation: 2),
    iconTheme: const IconThemeData(color: Colors.blue),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF51CCE7), // AppBar color
      secondary: Colors.lightBlue,
      error: Colors.green,
    ),
    canvasColor: Colors.white, // Background for canvas widgets
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white, // TextField background
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.blue,
      selectedItemColor: Colors.red,
      unselectedItemColor: Colors.blue.withOpacity(0.32),
      selectedIconTheme: const IconThemeData(color: Colors.red),
      showUnselectedLabels: true,
    ),
  );
}

/// Returns ThemeData for dark mode
ThemeData darkThemeData(BuildContext context) {
  return ThemeData.dark().copyWith(
    cardTheme: const CardThemeData(color: Color.fromRGBO(29, 62, 93, 1)),
    primaryColor: Colors.red,
    scaffoldBackgroundColor: Colors.black,
    appBarTheme: const AppBarTheme(
        color: Color.fromRGBO(29, 62, 93, 1), centerTitle: false, elevation: 0),
    colorScheme: const ColorScheme.dark().copyWith(
      surface: Color.fromRGBO(29, 62, 93, 1),
      primary: Color.fromRGBO(29, 62, 93, 1),
      secondary: Colors.lightBlue,
      error: Colors.green,
    ),
    canvasColor: const Color.fromRGBO(29, 29, 29, 1),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.grey.shade900,
      unselectedItemColor: Colors.grey,
      selectedItemColor: Colors.white,
      selectedIconTheme: const IconThemeData(color: Colors.white),
      showUnselectedLabels: true,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFF424242), // TextField background in dark mode
    ),
    textSelectionTheme: const TextSelectionThemeData(
      selectionColor: Colors.blue,
      cursorColor: Colors.blue,
      selectionHandleColor: Colors.blue,
    ),
  );
}

/// -------------------------
/// Helper color functions
/// -------------------------

// Returns a modified primary color depending on theme
Color getModifiedColor(bool isDarkMode) {
  return isDarkMode
      ? const Color.fromRGBO(29, 62, 93, 1).withOpacity(0.7)
      : const Color(0xFF3874EA);
}

// Returns light grey or blue depending on theme
Color getLightGreyAndBlueColor(bool isDarkMode) {
  return isDarkMode ? const Color.fromARGB(255, 210, 210, 210) : const Color(0xFF3874EA);
}

// Background color for medicine search screens
Color backgroundColorOfTheMedicinSearchScreens(bool isDarkMode) {
  return isDarkMode ? Colors.black : const Color(0xFF51CCE7);
}

// Background color for card text
Color cardTextColorBackground(bool isDarkMode) {
  return isDarkMode
      ? const Color.fromRGBO(29, 62, 93, 1).withOpacity(.8)
      : const Color.fromARGB(255, 198, 193, 193);
}

// Color for logos in search screens
Color logoOfTheSearchScreens(bool isDarkMode) {
  return isDarkMode ? const Color.fromRGBO(29, 62, 93, 1) : Colors.black;
}

// Fill color for select day screen
Color fillColorOfTheSelectDayScreen(bool isDarkMode) {
  return isDarkMode ? Colors.black : const Color(0xFF66B2FF);
}

// Background fill for TextFields
Color textFieldFillColor(bool isDarkMode) {
  return isDarkMode ? const Color.fromRGBO(29, 62, 93, 1).withOpacity(0.7) : Colors.white;
}

// Fill color for TextFields without opacity
Color textFieldFillColorNoOpacity(bool isDarkMode) {
  return isDarkMode ? const Color.fromRGBO(20, 40, 60, 1) : Colors.white;
}

// Text fill color
Color textFillColor(bool isDarkMode) {
  return isDarkMode ? const Color.fromRGBO(29, 62, 93, 1).withOpacity(0.7) : Colors.black;
}

// Dialog background colors
Color dialogColors(bool isDarkMode) {
  return isDarkMode ? const Color.fromRGBO(29, 62, 93, 1).withOpacity(0.7) : const Color.fromARGB(255, 235, 229, 229);
}

// Black or white depending on theme
Color blackWhiteColor(bool isDarkMode) => isDarkMode ? Colors.white : Colors.black;

// Black or gray depending on theme
Color blackGrayColor(bool isDarkMode) => isDarkMode ? const Color.fromARGB(255, 210, 210, 210) : Colors.black;

// White or black depending on theme
Color whiteBlackColor(bool isDarkMode) => isDarkMode ? Colors.black : Colors.white;

// Gray or black depending on theme
Color greyBlackColor(bool isDarkMode) => isDarkMode ? Colors.black : const Color.fromARGB(255, 235, 229, 229);

// Light blue for dark mode or bright blue for light mode
Color lightBlueDarkBlue(bool isDarkMode) => isDarkMode ? const Color.fromRGBO(29, 62, 93, 1) : const Color(0xFF51CCE7);

// Button color (currently always white)
Color buttonTheme(bool isDarkMode) => Colors.white;

// Background for Scaffold
Color backgroundColorScaffolt(bool isDarkMode) => isDarkMode ? const Color.fromRGBO(29, 62, 93, 1).withOpacity(0.7) : Colors.grey;

// Gray/white combinations
Color greyWhiteColor(bool isDarkMode) => isDarkMode ? const Color.fromARGB(255, 235, 229, 229) : Colors.white;
Color darkGreyWhiteColor(bool isDarkMode) => isDarkMode ? const Color(0xFF424242) : Colors.white;
Color superdarkGreyWhiteColor(bool isDarkMode) => isDarkMode ? const Color.fromRGBO(29, 29, 29, 1) : Colors.white;

// Returns a standard blue depending on theme
Color getNotOpacitityStuntarColor(bool isDarkMode) {
  return isDarkMode ? const Color.fromRGBO(29, 62, 93, 1) : const Color(0xFF3874EA);
}
