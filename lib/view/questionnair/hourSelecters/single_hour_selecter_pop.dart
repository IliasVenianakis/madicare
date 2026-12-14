
import 'package:flutter/material.dart';
import 'hour_selecter.dart';

class PopTimeScreenQ extends StatelessWidget {
  int myPointer;
  PopTimeScreenQ({
    Key? key,
    required this.myPointer,
  }) : super(key: key);
  static const String id = 'PopTimeScreenQ';

  @override
  Widget build(BuildContext context) {
    return HourSelecter(
      myPointer: myPointer,
      navigator: () {
        Navigator.pop(
          context,
        );
      },
    );
  }
}
