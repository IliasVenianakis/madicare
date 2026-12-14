import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../constants/constantTexts.dart';
import '../../data/models/medicine.dart';
import '../models/mainCircularImage.dart';
import 'mainScreenCard.dart';
import '../theme/themes.dart';

///--------------------------------------------------------------
/// A widget that displays a welcome section with main image and text
class MyColumn extends StatelessWidget {
  const MyColumn({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the current theme mode from the provider
    final themeProvider = context.watch<ThemeCubit>().state;

    return Column(
      children: [
        // Circular main image at the top
        MainOpenImage(imageName: 'assets/images/mainOpenImage.png'),

        // Text section below the image
        Padding(
          padding: const EdgeInsets.only(left: 50, right: 50, bottom: 30),
          child: Column(
            children: [
              Text(
                'Welcome to our App.',
                textAlign: TextAlign.center,
                style: kTextForMainScreens(
                    greyWhiteColor(themeProvider.themeMode == ThemeMode.dark)),
              ),
              Text(
                'Here we will take care of your\'s medicine organization for you.',
                textAlign: TextAlign.center,
                style: kTextForMainScreens(
                    greyWhiteColor(themeProvider.themeMode == ThemeMode.dark)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

///--------------------------------------------------------------
/// Scrollable list with one card per dose of every medicine of the day.
class MySizeBox extends StatelessWidget {
  final List<Medicine> itemsBeforeSelectedDay; // medicines of the day

  const MySizeBox({super.key, required this.itemsBeforeSelectedDay});

  @override
  Widget build(BuildContext context) {
    // One entry per dose, ordered by time of day.
    final doses = <(Medicine, int)>[
      for (final m in itemsBeforeSelectedDay)
        for (var i = 0; i < m.doseCount; i++) (m, i),
    ]..sort((a, b) {
        final ta = a.$1.dateTimeList[a.$2], tb = b.$1.dateTimeList[b.$2];
        return (ta.hour * 60 + ta.minute).compareTo(tb.hour * 60 + tb.minute);
      });

    return Expanded(
      child: ListView.builder(
        itemCount: doses.length,
        itemBuilder: (context, index) {
          final (medicine, doseIndex) = doses[index];
          return Padding(
            padding: const EdgeInsets.only(top: 8.0, left: 8, right: 8),
            child: MyDialog(medicine: medicine, cardNumber: doseIndex),
          );
        },
      ),
    );
  }
}
