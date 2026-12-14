
import 'package:flutter/material.dart';
import '../../../controller/models/simpleNavigator.dart';
import 'hour_selecter.dart';

class TimeScreenQ extends StatelessWidget {

  TimeScreenQ({Key? key}) : super(key: key);
  static const String id = 'TimeScreenQ';

  @override
  Widget build(BuildContext context) {
    return HourSelecter(
      myPointer: 0,
      navigator: () {
        openSummary(context);
      },
    );
  }
}
