import 'package:flutter/material.dart';

import 'app_language.dart';
import 'language_screen.dart';

/// Shows the language picker on first launch, then the app.
class LanguageGate extends StatefulWidget {
  const LanguageGate({super.key, required this.child});

  final Widget child;

  @override
  State<LanguageGate> createState() => _LanguageGateState();
}

class _LanguageGateState extends State<LanguageGate> {
  final _store = LanguageStore();
  bool _loading = true;
  bool _needsChoice = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final saved = await _store.load();
    if (!mounted) return;
    setState(() {
      _needsChoice = saved == null;
      _loading = false;
    });
  }

  Future<void> _choose(AppLanguage language) async {
    await _store.save(language);
    if (mounted) setState(() => _needsChoice = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_needsChoice) {
      return LanguageScreen(onContinue: _choose);
    }
    return widget.child;
  }
}