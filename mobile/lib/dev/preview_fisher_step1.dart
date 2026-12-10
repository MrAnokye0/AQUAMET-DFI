import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../features/onboarding/fisher_onboarding_flow.dart';
import '../features/onboarding/fisher_setup.dart';
import '../features/onboarding/fisher_setup_repository.dart';

class _FakeRepo implements FisherSetupRepository {
  @override
  Future<bool> isPhoneTaken({required String uid, required String phone}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return phone == '+233240000000';
  }

  @override
  Future<void> save({required String uid, required FisherSetup setup}) async {
    debugPrint('SAVE: ${setup.name} | ${setup.phone} | ${setup.landingSite} | '
        '${setup.canoeName} ${setup.registration} | ${setup.crew} | '
        '${setup.gear} | ${setup.fish}');
    await Future<void>.delayed(const Duration(seconds: 1));
  }
}

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: FisherOnboardingFlow(
        uid: 'preview',
        repository: _FakeRepo(),
        onExit: () => debugPrint('Exit'),
        onDone: () => debugPrint('Done'),
      ),
    ),
  );
}