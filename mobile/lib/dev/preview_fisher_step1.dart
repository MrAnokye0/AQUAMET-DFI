import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../features/onboarding/fisher_onboarding_flow.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: FisherOnboardingFlow(onExit: () => debugPrint('Exit')),
    ),
  );
}