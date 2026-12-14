import 'dart:convert';

import 'package:crypto/crypto.dart';

/// SHA-256 of the password (used for the offline login).
String hashPassword(String password) =>
    sha256.convert(utf8.encode(password)).toString();
