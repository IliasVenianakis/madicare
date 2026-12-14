import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:medicare/controller/theme/themes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationDialog extends StatefulWidget {
  static const String id = 'dialog';

  NotificationDialog({
    super.key,
  });

  @override
  State<NotificationDialog> createState() => _NotificationDialogState();
}

class _NotificationDialogState extends State<NotificationDialog> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;

    return SimpleDialog(
      contentPadding: const EdgeInsets.all(0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
          width: MediaQuery.of(context).size.width * 0.8,
          child: IntrinsicHeight(
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                      color: dialogColors(
                          themeProvider.themeMode == ThemeMode.dark)),
                  height: MediaQuery.of(context).size.height * 0.075,
                  width: double.infinity,
                ),
                Container(
                  decoration: BoxDecoration(
                      color: whiteBlackColor(
                          themeProvider.themeMode == ThemeMode.dark)),
                  height: MediaQuery.of(context).size.height * 0.35,
                  child: const Column(
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(top: 12.0, bottom: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(30),
                          bottomRight: Radius.circular(30),
                        ),
                        color: dialogColors(
                            themeProvider.themeMode == ThemeMode.dark)),
                    width: double.infinity,
                    child: Padding(
                      padding:
                          const EdgeInsets.only(left: 24.0, top: 24, right: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          GestureDetector(
                            onTap: () {
                              log('skip');
                            },
                            child: const SizedBox(
                              child: Column(
                                children: <Widget>[
                                  Icon(Icons.cancel_outlined),
                                  Text('Skip'),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 28.0),
                            child: GestureDetector(
                              onTap: () {
                                // Handle "Take" action
                                log('Take');
                              },
                              child: const SizedBox(
                                child: Column(
                                  children: <Widget>[
                                    Icon(Icons.check_circle_outline),
                                    Text('Take'),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              // Handle "Reschedule" action
                              log('Reschedule');
                            },
                            child: const SizedBox(
                              child: Column(
                                children: <Widget>[
                                  Icon(Icons.alarm_rounded),
                                  Text('Reschedule'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
