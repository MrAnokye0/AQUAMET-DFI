import 'package:flutter/material.dart';

import 'fisher_setup.dart';
import 'fisher_setup_repository.dart';
import 'fisher_step1_profile.dart';
import 'fisher_step2_canoe.dart';
import 'fisher_step3_gear.dart';
import 'fisher_step4_permissions.dart';
import 'ready_screen.dart';

/// Holds the step number and the answers, and shows the current step.
class FisherOnboardingFlow extends StatefulWidget {
  const FisherOnboardingFlow({
    super.key,
    required this.uid,
    required this.onDone,
    this.onExit,
    this.repository,
  });

  final String uid;

  /// Called when the user presses "Go to my home".
  final VoidCallback onDone;

  /// Called when the user presses Back on step 1.
  final VoidCallback? onExit;

  final FisherSetupRepository? repository;

  @override
  State<FisherOnboardingFlow> createState() => _FisherOnboardingFlowState();
}

class _FisherOnboardingFlowState extends State<FisherOnboardingFlow> {
  final FisherSetup _setup = FisherSetup();
  final PermissionChoices _perms = PermissionChoices();
  late final FisherSetupRepository _repo =
      widget.repository ?? FisherSetupRepository();
  int _step = 1;
  bool _saving = false;
  String? _error;

  void _go(int step) => setState(() => _step = step);

  Future<void> _finish() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _repo.save(uid: widget.uid, setup: _setup).timeout(const Duration(seconds: 15));
      if (mounted) _go(5);
    } catch (e) {
      debugPrint('ONBOARDING SAVE ERROR: $e');
      if (mounted) setState(() => _error = 'Could not save. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_step) {
      case 1:
        return FisherStep1Profile(
          initialName: _setup.name,
          initialSite: _setup.landingSite.isEmpty ? null : _setup.landingSite,
          initialPhone: _setup.phone,
          isPhoneTaken: (p) => _repo.isPhoneTaken(uid: widget.uid, phone: p),
          onBack: widget.onExit,
          onNext: (name, site, phone) {
            _setup.name = name;
            _setup.landingSite = site;
            _setup.phone = phone;
            _go(2);
          },
        );
      case 2:
        return FisherStep2Canoe(
          setup: _setup,
          onBack: () => _go(1),
          onNext: () => _go(3),
        );
      case 3:
        return FisherStep3Gear(
          setup: _setup,
          onBack: () => _go(2),
          onNext: () => _go(4),
        );
      case 4:
        return FisherStep4Permissions(
          choices: _perms,
          busy: _saving,
          error: _error,
          onBack: () => _go(3),
          onFinish: _finish,
        );
      default:
        return ReadyScreen(onContinue: widget.onDone);
    }
  }
}