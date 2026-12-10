import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../shared/widgets.dart';

class ReadyScreen extends StatelessWidget {
  const ReadyScreen({
    super.key,
    required this.onContinue,
    this.busy = false,
    this.error,
  });

  final VoidCallback onContinue;
  final bool busy;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 190,
                    height: 190,
                    decoration: const BoxDecoration(
                      color: Color(0x2686BF41),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFFA2D857), Color(0xFF6FAE2E)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Icon(Icons.check, size: 80, color: AppTheme.navy),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'You’re ready',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Your canoe, crew and gear are saved. Fish safe today.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Color(0xFF4A6272)),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.danger),
                    ),
                  ],
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: BigButton(
                      label: 'Go to my home',
                      style: BigButtonStyle.green,
                      height: 72,
                      onPressed: busy ? null : onContinue,
                    ),
                  ),
                  if (busy) ...[
                    const SizedBox(height: 14),
                    const CircularProgressIndicator(color: AppTheme.ocean),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}