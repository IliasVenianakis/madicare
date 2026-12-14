import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_time_picker_spinner/flutter_time_picker_spinner.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../controller/theme/themes.dart';

class TimePickerWidget extends StatefulWidget {
  final DateTime initialTime;
  final Function(DateTime) onTimeChange;

  TimePickerWidget({required this.initialTime, required this.onTimeChange});

  @override
  _TimePickerWidgetState createState() => _TimePickerWidgetState();
}

class _TimePickerWidgetState extends State<TimePickerWidget> {
  late DateTime _dateTime;

  @override
  void initState() {
    super.initState();
    _dateTime = widget.initialTime;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return TimePickerSpinner(
      is24HourMode: false,
      normalTextStyle: TextStyle(fontSize: 24, color: Colors.grey),
      highlightedTextStyle: TextStyle(
          fontSize: 24,
          color: blackWhiteColor(themeProvider.themeMode == ThemeMode.dark)),
      spacing: 36,
      itemHeight: 60,
      isForce2Digits: true,
      minutesInterval: 1,
      time: _dateTime,
      onTimeChange: (time) {
        setState(() {
          widget.onTimeChange(time);
          _dateTime = time;
        });
      },
    );
  }
}
