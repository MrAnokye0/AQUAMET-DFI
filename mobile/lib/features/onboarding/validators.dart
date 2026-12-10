import 'dart:math';

import 'package:flutter/services.dart';

String cleanName(String raw) => raw
    .trim()
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAll(RegExp(r'[\s.,]+$'), '');

/// Returns +233XXXXXXXXX for a valid Ghana mobile number, otherwise null.
String? normalizeGhanaPhone(String raw) {
  var d = raw.replaceAll(RegExp(r'[^0-9+]'), '');
  if (d.startsWith('+')) d = d.substring(1);
  if (d.startsWith('233')) {
    d = d.substring(3);
  } else if (d.startsWith('0')) {
    d = d.substring(1);
  }
  if (!RegExp(r'^[25][0-9]{8}$').hasMatch(d)) return null;
  return '+233$d';
}

/// Formats text as AA-AA-0000 while typing.
String formatRegistration(String raw) {
  final kept = StringBuffer();
  var n = 0;
  for (final ch in raw.toUpperCase().split('')) {
    final isLetter = RegExp(r'^[A-Z]$').hasMatch(ch);
    final isDigit = RegExp(r'^[0-9]$').hasMatch(ch);
    if (n < 4 ? isLetter : (n < 8 && isDigit)) {
      kept.write(ch);
      n++;
    }
  }
  final s = kept.toString();
  final out = StringBuffer(s.substring(0, min(2, s.length)));
  if (s.length > 2) out.write('-${s.substring(2, min(4, s.length))}');
  if (s.length > 4) out.write('-${s.substring(4)}');
  return out.toString();
}

bool isValidRegistration(String v) =>
    RegExp(r'^[A-Z]{2}-[A-Z]{2}-[0-9]{4}$').hasMatch(v);

class RegistrationFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = formatRegistration(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}