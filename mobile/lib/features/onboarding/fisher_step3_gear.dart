import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import 'onboarding_scaffold.dart';
import 'fisher_setup.dart';

const gearOptions = <(String, IconData)>[
  ('Purse seine', Icons.blur_circular),
  ('Beach seine', Icons.beach_access),
  ('Drift gillnet', Icons.grid_on),
  ('Set net', Icons.square_foot),
  ('Hook and line', Icons.phishing),
  ('Longline', Icons.linear_scale),
  ('Cast net', Icons.radar),
];

const fishOptions = <String>[
  'Sardinella',
  'Anchovy',
  'Mackerel',
  'Tuna',
  'Tilapia',
  'Barracuda',
  'Red snapper',
];

class FisherStep3Gear extends StatefulWidget {
  const FisherStep3Gear({
    super.key,
    required this.setup,
    required this.onNext,
    required this.onBack,
  });

  final FisherSetup setup;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  State<FisherStep3Gear> createState() => _FisherStep3GearState();
}

class _FisherStep3GearState extends State<FisherStep3Gear> {
  late final Set<String> _gear = {...widget.setup.gear};
  late final Set<String> _fish = {...widget.setup.fish};

  void _save() {
    widget.setup.gear = {..._gear};
    widget.setup.fish = {..._fish};
  }

  void _toggle(Set<String> set, String value) {
    setState(() => set.contains(value) ? set.remove(value) : set.add(value));
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      title: 'Gear and fish',
      step: 3,
      totalSteps: 4,
      canNext: _gear.isNotEmpty,
      onBack: () {
        _save();
        widget.onBack();
      },
      onNext: () {
        _save();
        widget.onNext();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gear you use',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text('Choose one or more'),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) {
              const gap = 10.0;
              final w = (box.maxWidth - gap * 2) / 3;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final g in gearOptions)
                    SizedBox(
                      width: w,
                      child: _GearCard(
                        label: g.$1,
                        icon: g.$2,
                        selected: _gear.contains(g.$1),
                        onTap: () => _toggle(_gear, g.$1),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          const Text(
            'Fish you usually catch',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in fishOptions)
                _FishChip(
                  label: f,
                  selected: _fish.contains(f),
                  onTap: () => _toggle(_fish, f),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GearCard extends StatelessWidget {
  const _GearCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 92,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFEAF3F8) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppTheme.ocean : const Color(0xFFE3E8EB),
              width: selected ? 3 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 30, color: AppTheme.navy),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FishChip extends StatelessWidget {
  const _FishChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: selected ? AppTheme.ocean : Colors.white,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? AppTheme.ocean : const Color(0xFFE3E8EB),
              width: 2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.set_meal,
                size: 18,
                color: selected ? Colors.white : AppTheme.ocean,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppTheme.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}