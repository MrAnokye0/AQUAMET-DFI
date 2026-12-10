import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import 'fisher_setup.dart';
import 'onboarding_scaffold.dart';
import 'validators.dart';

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
  final _form = GlobalKey<FormState>();
  late final TextEditingController _canoe;
  late final TextEditingController _reg;
  late final TextEditingController _captain;
  late final TextEditingController _crewInput;
  late BoatType _type;
  late List<String> _crew;
  String? _crewError;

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
  }

  @override
  void dispose() {
    _canoe.dispose();
    _reg.dispose();
    _captain.dispose();
    _crewInput.dispose();
    super.dispose();
  }

  void _addCrew() {
    final name = cleanName(_crewInput.text);
    if (name.length < 2) return;
    setState(() {
      _crew.add(name);
      _crewInput.clear();
      _crewError = null;
    });
  }

  void _save() {
    final s = widget.setup;
    s.canoeName = cleanName(_canoe.text);
    s.registration = _reg.text.trim();
    s.boatType = _type;
    s.captain = cleanName(_captain.text);
    s.crew = List.of(_crew);
  }

  void _next() {
    _addCrew();
    final ok = _form.currentState!.validate();
    setState(() => _crewError = _crew.isEmpty ? 'Add at least one crew member' : null);
    if (!ok || _crew.isEmpty) return;
    _save();
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      title: 'Your canoe',
      step: 2,
      totalSteps: 4,
      onBack: () {
        _save();
        widget.onBack();
      },
      onNext: _next,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _canoe,
              textCapitalization: TextCapitalization.words,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(
                labelText: 'Canoe name *',
                prefixIcon: Icon(Icons.directions_boat_outlined),
              ),
              validator: (v) =>
                  cleanName(v ?? '').length < 2 ? 'Enter the canoe name' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _reg,
              textCapitalization: TextCapitalization.characters,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              inputFormatters: [RegistrationFormatter()],
              decoration: const InputDecoration(
                labelText: 'Registration number *',
                hintText: 'GH-CP-0412',
                helperText: 'Format: GH-CP-0000',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (v) => isValidRegistration(v ?? '')
                  ? null
                  : 'Use the format GH-CP-0412',
            ),
            const SizedBox(height: 18),
            const Text(
              'Boat type *',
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
            TextFormField(
              controller: _captain,
              textCapitalization: TextCapitalization.words,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(
                labelText: 'Captain *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) =>
                  cleanName(v ?? '').length < 2 ? 'Enter the captain\'s name' : null,
            ),
            const SizedBox(height: 18),
            const Text(
              'Crew *',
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
                    decoration: InputDecoration(
                      labelText: 'Add crew member',
                      prefixIcon: const Icon(Icons.person_add_alt),
                      errorText: _crewError,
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
          height: 88,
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