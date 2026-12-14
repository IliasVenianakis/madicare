import 'package:flutter/material.dart';

BoxDecoration getCustomBoxDecoration(bool currentThemeMode) {
  if (!currentThemeMode) {
    return BoxDecoration(
      color: const Color(0xFFCFCFCF),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(30),
        topRight: Radius.circular(30),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.shade600,
          offset: const Offset(0.0, 1.0),
          spreadRadius: 1,
          blurRadius: 6.0,
        ),
      ],
    );
  } else {
    return BoxDecoration(
      color: const Color(0xFF303030),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(30),
        topRight: Radius.circular(30),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.shade600,
          offset: const Offset(0.0, 1.0),
          spreadRadius: 1,
          blurRadius: 6.0,
        ),
      ],
    );
  }
}
