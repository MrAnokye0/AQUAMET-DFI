import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../shared/widgets.dart';

/// Shared layout for onboarding steps: header, progress bar, body, Next button.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.title,
    required this.step,
    required this.totalSteps,
    required this.child,
    required this.onNext,
    this.nextLabel = 'Next',
    this.onBack,
    this.canNext = true,
    this.busy = false,
    this.busyLabel = 'Please wait...',
  });

  final String title;
  final int step;
  final int totalSteps;
  final Widget child;
  final VoidCallback onNext;
  final String nextLabel;
  final VoidCallback? onBack;
  final bool canNext;
  final bool busy;
  final String busyLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    children: [
                      if (onBack != null) ...[
                        _RoundButton(
                          icon: Icons.arrow_back,
                          label: 'Back',
                          background: Colors.white,
                          foreground: AppTheme.navy,
                          onTap: onBack!,
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.navy,
                          ),
                        ),
                      ),
                      _RoundButton(
                        icon: Icons.volume_up,
                        label: 'Read aloud',
                        background: AppTheme.ocean,
                        foreground: Colors.white,
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Voice hints are coming soon'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (var i = 1; i <= totalSteps; i++) ...[
                            Expanded(
                              child: Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  color: i <= step
                                      ? AppTheme.ocean
                                      : const Color(0xFFE3E8EB),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            ),
                            if (i < totalSteps) const SizedBox(width: 8),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Step $step of $totalSteps',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.ocean,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: child,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: BigButton(
                      label: busy ? busyLabel : nextLabel,
                      onPressed: (canNext && !busy) ? onNext : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.navy.withValues(alpha: 0.12),
                blurRadius: 16,
                spreadRadius: -4,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(icon, color: foreground),
        ),
      ),
    );
  }
}