import 'package:day_night_switcher/day_night_switcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'themes.dart';

/// Toggle between light and dark theme.
class ChangeThemeButtonWidget extends StatelessWidget {
  const ChangeThemeButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().state.isDark;
    return DayNightSwitcher(
      isDarkModeEnabled: isDark,
      onStateChanged: (dark) => context.read<ThemeCubit>().toggleTheme(dark),
    );
  }
}
