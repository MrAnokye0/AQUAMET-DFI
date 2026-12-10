import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import 'onboarding_scaffold.dart';

/// Sample list. Later this comes from the Firestore `landingSites` collection.
const sampleLandingSites = <String>[
  'Jamestown',
  'Tema',
  'Elmina',
  'Axim',
  'Keta',
];

String cleanName(String raw) =>
    raw.trim().replaceAll(RegExp(r'\s+'), ' ').replaceAll(RegExp(r'[\s.,]+$'), '');

class FisherStep1Profile extends StatefulWidget {
  const FisherStep1Profile({
    super.key,
    required this.onNext,
    this.onBack,
    this.initialName = '',
    this.initialSite,
  });

  final void Function(String name, String landingSite) onNext;
  final VoidCallback? onBack;
  final String initialName;
  final String? initialSite;

  @override
  State<FisherStep1Profile> createState() => _FisherStep1ProfileState();
}

class _FisherStep1ProfileState extends State<FisherStep1Profile> {
  late final TextEditingController _name;
  String? _site;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _name.addListener(() => setState(() {}));
    _site = widget.initialSite;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => cleanName(_name.text).length >= 2 && _site != null;

  Future<void> _pickSite() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final site in sampleLandingSites)
              ListTile(
                minTileHeight: 56,
                leading: const Icon(Icons.place, color: AppTheme.ocean),
                title: Text(
                  site,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: site == _site
                    ? const Icon(Icons.check_circle, color: AppTheme.ocean)
                    : null,
                onTap: () => Navigator.pop(context, site),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _site = picked);
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      title: 'Your profile',
      step: 1,
      totalSteps: 4,
      onBack: widget.onBack,
      canNext: _valid,
      onNext: () => widget.onNext(cleanName(_name.text), _site!),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Center(
            child: Semantics(
              button: true,
              label: 'Add photo',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Photo upload comes in a later step'),
                  ),
                ),
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3F8),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.ocean, width: 3),
                  ),
                  child: const Icon(
                    Icons.photo_camera,
                    size: 48,
                    color: AppTheme.navy,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'Add photo',
              style: TextStyle(
                color: AppTheme.ocean,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Your name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: _pickSite,
            borderRadius: BorderRadius.circular(16),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Community or landing site',
                prefixIcon: Icon(Icons.place_outlined),
                suffixIcon: Icon(Icons.arrow_drop_down),
              ),
              child: Text(
                _site ?? 'Choose landing site',
                style: TextStyle(
                  fontSize: 16,
                  color: _site == null ? const Color(0xFF4A6272) : AppTheme.navy,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}