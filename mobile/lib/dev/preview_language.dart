import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../features/language/language_screen.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: LanguageScreen(
        onContinue: (language) => debugPrint('Chosen: ${language.label}'),
      ),
    ),
  );
}