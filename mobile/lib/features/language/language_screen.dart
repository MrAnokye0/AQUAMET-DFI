import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../shared/widgets.dart';
import 'app_language.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({
    super.key,
    required this.onContinue,
    this.initial = AppLanguage.english,
  });

  final AppLanguage initial;
  final ValueChanged<AppLanguage> onContinue;

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  late AppLanguage _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Choose language',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tap your language',
                    style: TextStyle(fontSize: 16, color: Color(0xFF4A6272)),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.separated(
                      itemCount: AppLanguage.values.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final lang = AppLanguage.values[i];
                        return _LanguageCard(
                          language: lang,
                          selected: lang == _selected,
                          onTap: () => setState(() => _selected = lang),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  BigButton(
                    label: 'Continue',
                    onPressed: () => widget.onContinue(_selected),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return Semantics(
      button: true,
      selected: selected,
      label: language.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: radius,
            border: Border.all(
              color: selected ? AppTheme.ocean : const Color(0xFFE3E8EB),
              width: selected ? 3 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.navy.withValues(alpha: 0.08),
                blurRadius: 24,
                spreadRadius: -8,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? AppTheme.ocean : const Color(0xFFEAF3F8),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  language.code,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppTheme.ocean,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  language.label,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navy,
                  ),
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle, color: AppTheme.ocean, size: 28),
            ],
          ),
        ),
      ),
    );
  }
}