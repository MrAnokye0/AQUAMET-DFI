import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import 'fisher_setup.dart';
import 'onboarding_scaffold.dart';

class FisherStep2Canoe extends StatefulWidget {
  const FisherStep2Canoe({
    super.key,
    required this.setup,
    required this.onNext,
    required this.onBack,
  });

  final FisherSetup setup;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  State<FisherStep2Canoe> createState() => _FisherStep2CanoeState();
}

class _FisherStep2CanoeState extends State<FisherStep2Canoe> {
  late final TextEditingController _canoe;
  late final TextEditingController _reg;
  late final TextEditingController _captain;
  late final TextEditingController _crewInput;
  late BoatType _type;
  late List<String> _crew;

  @override
  void initState() {
    super.initState();
    final s = widget.setup;
    _canoe = TextEditingController(text: s.canoeName);
    _reg = TextEditingController(text: s.registration);
    _captain = TextEditingController(text: s.captain);
    _crewInput = TextEditingController();
    _type = s.boatType;
    _crew = List.of(s.crew);
    for (final c in [_canoe, _reg, _captain]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _canoe.dispose();
    _reg.dispose();
    _captain.dispose();
    _crewInput.dispose();
    super.dispose();
  }

  bool get _valid => _canoe.text.trim().isNotEmpty;

  void _addCrew() {
    final name = _crewInput.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _crew.add(name);
      _crewInput.clear();
    });
  }

  void _save() {
    final s = widget.setup;
    s.canoeName = _canoe.text.trim();
    s.registration = _reg.text.trim();
    s.boatType = _type;
    s.captain = _captain.text.trim();
    s.crew = List.of(_crew);
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      title: 'Your canoe',
      step: 2,
      totalSteps: 4,
      canNext: _valid,
      onBack: () {
        _save();
        widget.onBack();
      },
      onNext: () {
        _save();
        widget.onNext();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _canoe,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Canoe name',
              prefixIcon: Icon(Icons.directions_boat_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _reg,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Registration number',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Boat type',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final t in BoatType.values) ...[
                Expanded(
                  child: _TypeCard(
                    type: t,
                    selected: t == _type,
                    onTap: () => setState(() => _type = t),
                  ),
                ),
                if (t != BoatType.values.last) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _captain,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Captain',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Crew',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _crew.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                height: 52,
                padding: const EdgeInsets.only(left: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE3E8EB)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person, size: 20, color: AppTheme.navy),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _crew[i],
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove ${_crew[i]}',
                      icon: const Icon(Icons.close, color: AppTheme.danger),
                      onPressed: () => setState(() => _crew.removeAt(i)),
                    ),
                  ],
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _crewInput,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addCrew(),
                  decoration: const InputDecoration(
                    labelText: 'Add crew member',
                    prefixIcon: Icon(Icons.person_add_alt),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 56,
                height: 56,
                child: IconButton.filled(
                  tooltip: 'Add',
                  onPressed: _addCrew,
                  icon: const Icon(Icons.add),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final BoatType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = switch (type) {
      BoatType.paddle => Icons.kayaking,
      BoatType.motor => Icons.directions_boat,
      BoatType.semiIndustrial => Icons.sailing,
    };
    return Semantics(
      button: true,
      selected: selected,
      label: type.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 100,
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
              Icon(icon, size: 28, color: AppTheme.navy),
              const SizedBox(height: 4),
              Text(
                type.label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}