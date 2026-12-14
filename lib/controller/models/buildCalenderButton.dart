import 'package:flutter/material.dart';
import 'package:medicare/controller/buttons/calenderButton.dart';

Widget buildCalenderButton(
    bool pointer, DateTime selectedDay, VoidCallback onPressed) {
  if (selectedDay.day != DateTime.now().day && pointer == true) {
    return CalenderButton(
      onPressed: onPressed,
      calenderButtonText: 'Today',
      calenderButtonBool: true,
      calenderButtonDayTime: selectedDay,
    );
  } else if (selectedDay.day != DateTime.now().day && pointer == false) {
    return CalenderButton(
      onPressed: onPressed,
      calenderButtonText: 'Today',
      calenderButtonBool: false,
      calenderButtonDayTime: selectedDay,
    );
  } else {
    return CalenderButton(
      onPressed: onPressed,
      calenderButtonText: 'Today',
      calenderButtonBool: false,
      calenderButtonDayTime: selectedDay,
    );
  }
}
