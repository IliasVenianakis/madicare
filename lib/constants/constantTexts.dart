import 'package:flutter/material.dart';
//const values
TextStyle kTextForMainScreens(Color colorz) {
  return TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 22,
    fontFamily: 'RobotoSlab',
    color: colorz,
  );
}

TextStyle kTextForFifthScreen(Color colorz) {
  return TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 18,
    fontFamily: 'Inter',
    color: colorz,
  );
}

TextStyle kTextForScreensVerians(Color colorz) {
  return TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 20,
    fontFamily: 'RobotoSlab',
    color: colorz,
  );
}

const kWhiteTextStyle = TextStyle(
  color: Colors.white,
  fontFamily: 'RobotoSlab',
  fontSize: 14,
);

const kQuestionnairTextStyle = TextStyle(
  color: Colors.white,
  fontWeight: FontWeight.w600,
  fontSize: 24,
  fontFamily: 'Inter',
);

const kHeadingTextStyle = TextStyle(
  color: Colors.white,
  fontSize: 26,
  fontWeight: FontWeight.bold,
  fontFamily: 'RobotoSlab',
  letterSpacing: 1,
);

const kdecorationText = InputDecoration(
  hintText: 'Enter your value here.',
  hintStyle: TextStyle(color: Colors.lightBlueAccent),
  contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 20.0),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(32.0)),
  ),
  enabledBorder: OutlineInputBorder(
    borderSide: BorderSide(color: Colors.lightBlueAccent, width: 1.0),
    borderRadius: BorderRadius.all(Radius.circular(32.0)),
  ),
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(color: Colors.lightBlueAccent, width: 2.0),
    borderRadius: BorderRadius.all(Radius.circular(32.0)),
  ),
);
