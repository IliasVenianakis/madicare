import 'package:flutter/material.dart';
import 'package:medicare/controller/mainScreenWidgets/myFutureBuilder.dart';
import 'package:medicare/controller/theme/themes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:medicare/controller/models/buildCalenderButton.dart';

// Main screen that displays a weekly calendar and medicine data for the selected day
class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);
  static const String id = 'MainScreen';

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {

  // Calendar settings
  final CalendarFormat _calendarFormat = CalendarFormat.week;
  DateTime _focusedDay = DateTime.now(); // Current focused day on calendar
  DateTime _selectedDay = DateTime.now(); // Currently selected day

  // Internal state for swipe updates
  int myInteger = 0;
  bool dateUpdated = false;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    // Background color depends on dark/light theme
    final canvasColor = themeProvider.themeMode == ThemeMode.dark
        ? darkThemeData(context).canvasColor
        : lightThemeData(context).canvasColor;

    return GestureDetector(
      // Handle swipe left/right to change selected date
      onHorizontalDragUpdate: (details) {
        if (details.primaryDelta! > 0 && !dateUpdated) {
          // Swiping to the right → go to previous day
          setState(() {
            _focusedDay = _focusedDay.subtract(const Duration(days: 1));
            _selectedDay = _selectedDay.subtract(const Duration(days: 1));
            dateUpdated = true;
          });
        } else if (details.primaryDelta! < 0 && !dateUpdated) {
          // Swiping to the left → go to next day
          setState(() {
            _focusedDay = _focusedDay.add(const Duration(days: 1));
            _selectedDay = _selectedDay.add(const Duration(days: 1));
            dateUpdated = true;
          });
        }
      },
      onHorizontalDragEnd: (details) {
        // Reset flag when swipe ends to allow new swipes
        dateUpdated = false;
      },
      child: Column(
        children: [
          // Calendar container
          Container(
            color: canvasColor,
            child: Column(
              children: [
                // Calendar widget
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: calendarMethod(),
                ),
                // Row with "previous/next" buttons and selected day display
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    // Previous day button
                    buildCalenderButton(
                      DateTime.now().isAfter(_selectedDay), // Disable if past?
                      _selectedDay,
                          () {
                        setState(() {
                          _selectedDay = DateTime.now();
                          _focusedDay = DateTime.now();
                        });
                      },
                    ),
                    // Display selected day in readable format
                    Text(
                      _selectedDay.day != DateTime.now().day
                          ? '${DateFormat().add_EEEE().format(_selectedDay)}, ${DateFormat().add_d().format(_selectedDay)} ${DateFormat().add_MMM().format(_selectedDay)}'
                          : 'Today, ${DateFormat().add_d().format(_selectedDay)} ${DateFormat().add_MMM().format(_selectedDay)}',
                      style: const TextStyle(
                        color: Color(0xFF51CCE6),
                      ),
                    ),
                    // Next day button
                    buildCalenderButton(
                        DateTime.now().isBefore(_selectedDay), // Disable if future?
                        _selectedDay,
                            () {
                          setState(() {
                            _selectedDay = DateTime.now();
                            _focusedDay = DateTime.now();
                          });
                        })
                  ],
                ),
              ],
            ),
          ),

          // Medicines of the selected day (from the MedicinesBloc)
          MedicinesOfDay(selectedDay: _selectedDay),
        ],
      ),
    );
  }

  // Helper method to build the TableCalendar widget
  TableCalendar<dynamic> calendarMethod() {
    return TableCalendar(
      focusedDay: _focusedDay,
      calendarFormat: _calendarFormat,
      firstDay: DateTime.utc(2003, 1, 1), // earliest selectable date
      lastDay: DateTime.utc(2043, 1, 1), // latest selectable date
      selectedDayPredicate: (day) {
        // Highlight the selected day
        return isSameDay(_selectedDay, day);
      },
      headerVisible: false, // hide default header
      calendarStyle: const CalendarStyle(
        isTodayHighlighted: true, // highlight current day
        weekendTextStyle: TextStyle(
          color: Colors.red, // weekends in red
        ),
      ),
      // Update state when a day is tapped
      onDaySelected: (selectedDay, focusedDay) {
        if (!isSameDay(_selectedDay, selectedDay)) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        }
      },
    );
  }
}
