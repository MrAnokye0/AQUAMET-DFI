import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../auth/auth_service.dart';
import '../../core/app_theme.dart';
import '../onboarding/fisher_onboarding_flow.dart';
import '../weather/weather_data.dart';
import '../weather/weather_screen.dart';
import 'fisher_home_screen.dart';

/// Decides what a signed-in fisher sees: setup steps first, then Home.
class FisherShell extends StatefulWidget {
  const FisherShell({
    super.key,
    required this.uid,
    required this.fallbackName,
    required this.auth,
  });

  final String uid;
  final String fallbackName;
  final AuthService auth;

  @override
  State<FisherShell> createState() => _FisherShellState();
}

class _FisherShellState extends State<FisherShell> {
  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _user =
      FirebaseFirestore.instance.collection('users').doc(widget.uid).snapshots();
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _catches =
      FirebaseFirestore.instance
          .collection('catches')
          .where('fisherUid', isEqualTo: widget.uid)
          .snapshots(includeMetadataChanges: true);

  /// Decided once, so the "You're ready" screen is not skipped when the
  /// profile flips to onboardingComplete during the final save.
  bool? _showOnboarding;

  void _soon(String what) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$what comes in a later step')));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _user,
      builder: (context, snap) {
        if (snap.hasError) {
          return _Message(
            text: 'We could not load your profile.',
            auth: widget.auth,
          );
        }
        if (!snap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final data = snap.data!.data() ?? <String, dynamic>{};
        _showOnboarding ??= data['onboardingComplete'] != true;
        if (_showOnboarding!) {
          return FisherOnboardingFlow(
            uid: widget.uid,
            onDone: () => setState(() => _showOnboarding = false),
          );
        }

        final saved = (data['name'] as String?)?.trim() ?? '';
        final name = saved.isNotEmpty ? saved : widget.fallbackName;
        final site = data['landingSiteName'] as String? ?? '';
        final weather = WeatherData.sample();

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _catches,
          builder: (context, catches) {
            final pending = catches.data?.docs
                    .where((d) => d.metadata.hasPendingWrites)
                    .length ??
                0;
            return FisherHomeScreen(
              name: name,
              safety: weather.safety,
              pendingRecords: pending,
              unreadAnnouncements: 0,
              weatherSummary: '${weather.tempC}°C · ${weather.condition}',
              seaSummary:
                  'Waves ${weather.waveM.toStringAsFixed(1)} m · Wind ${weather.windKmh.round()} km/h ${weather.windDir}',
              onWeather: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => WeatherScreen(data: weather),
                ),
              ),
              onTab: (i) {
                if (i == 1) _soon('Log catch');
                if (i == 2) _soon('Map');
                if (i == 3) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _MePage(
                        name: name,
                        site: site,
                        auth: widget.auth,
                      ),
                    ),
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.auth});

  final String text;
  final AuthService auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: AppTheme.danger),
            const SizedBox(height: 12),
            Text(text),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: auth.signOut,
              style: FilledButton.styleFrom(minimumSize: const Size(160, 52)),
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Temporary Me page until the real profile and settings screen exists.
class _MePage extends StatelessWidget {
  const _MePage({required this.name, required this.site, required this.auth});

  final String name;
  final String site;
  final AuthService auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Me')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              name,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            if (site.isNotEmpty) Text('Landing site: $site'),
            const Spacer(),
            FilledButton(
              onPressed: () async {
                Navigator.of(context).popUntil((r) => r.isFirst);
                await auth.signOut();
              },
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}