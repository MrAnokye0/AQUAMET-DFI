import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_theme.dart';
import 'onboarding_scaffold.dart';
import 'validators.dart';

/// Sample list. Later this comes from the Firestore `landingSites` collection.
const sampleLandingSites = <String>[
  'Jamestown',
  'Tema',
  'Elmina',
  'Axim',
  'Keta',
];

class FisherStep1Profile extends StatefulWidget {
  const FisherStep1Profile({
    super.key,
    required this.onNext,
    required this.isPhoneTaken,
    this.onBack,
    this.initialName = '',
    this.initialSite,
    this.initialPhone = '',
  });

  final void Function(String name, String landingSite, String phone) onNext;
  final Future<bool> Function(String normalizedPhone) isPhoneTaken;
  final VoidCallback? onBack;
  final String initialName;
  final String? initialSite;
  final String initialPhone;

  @override
  State<FisherStep1Profile> createState() => _FisherStep1ProfileState();
}

class _FisherStep1ProfileState extends State<FisherStep1Profile> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  String? _site;
  String? _phoneError;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _phone = TextEditingController(text: widget.initialPhone);
    _site = widget.initialSite;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<String?> _pickSite() {
    return showModalBottomSheet<String>(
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
  }

  Future<void> _next() async {
    setState(() => _phoneError = null);
    if (!_form.currentState!.validate()) return;
    final phone = normalizeGhanaPhone(_phone.text)!;
    setState(() => _checking = true);
    try {
      final taken = await widget
          .isPhoneTaken(phone)
          .timeout(const Duration(seconds: 8));
      if (!mounted) return;
      if (taken) {
        setState(() => _phoneError = 'This number is already used by another account.');
        _form.currentState!.validate();
        return;
      }
      widget.onNext(cleanName(_name.text), _site!, phone);
    } catch (_) {
      if (!mounted) return;
      setState(() => _phoneError = 'Could not check this number. Check your connection and try again.');
      _form.currentState!.validate();
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      title: 'Your profile',
      step: 1,
      totalSteps: 4,
      onBack: widget.onBack,
      busy: _checking,
      busyLabel: 'Checking...',
      onNext: _next,
      child: Form(
        key: _form,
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
                    const SnackBar(content: Text('Photo upload comes in a later step')),
                  ),
                  child: Container(
                    width: 128,
                    height: 128,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3F8),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.ocean, width: 3),
                    ),
                    child: const Icon(Icons.photo_camera, size: 48, color: AppTheme.navy),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Add photo',
                style: TextStyle(color: AppTheme.ocean, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(
                labelText: 'Your name *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) =>
                  cleanName(v ?? '').length < 2 ? 'Enter your name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              maxLength: 16,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
              ],
              onChanged: (_) {
                if (_phoneError != null) setState(() => _phoneError = null);
              },
              decoration: const InputDecoration(
                labelText: 'Phone number *',
                hintText: '024 000 0000',
                counterText: '',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) {
                if (_phoneError != null) return _phoneError;
                return normalizeGhanaPhone(v ?? '') == null
                    ? 'Enter a valid Ghana mobile number'
                    : null;
              },
            ),
            const SizedBox(height: 16),
            FormField<String>(
              initialValue: _site,
              validator: (v) => v == null ? 'Choose your landing site' : null,
              builder: (state) => InkWell(
                onTap: () async {
                  final picked = await _pickSite();
                  if (picked != null) {
                    setState(() => _site = picked);
                    state.didChange(picked);
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Community or landing site *',
                    prefixIcon: const Icon(Icons.place_outlined),
                    suffixIcon: const Icon(Icons.arrow_drop_down),
                    errorText: state.errorText,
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
            ),
          ],
        ),
      ),
    );
  }
}