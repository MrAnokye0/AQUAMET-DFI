import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'auth/auth_service.dart';
import 'core/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/language/language_gate.dart';
import 'features/profile/profile_repository.dart';
import 'features/profile/role_screen.dart';
import 'firebase_options.dart';
import 'splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MyApp(auth: AuthService(), repo: ProfileRepository()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.auth, required this.repo});

  final AuthService auth;
  final ProfileRepository repo;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AQUAMET DFI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: SplashScreen(
        child: LanguageGate(child: AuthGate(auth: auth, repo: repo)),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.auth, required this.repo});

  final AuthService auth;
  final ProfileRepository repo;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: auth.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _Loading();
        }
        final user = snapshot.data;
        if (user == null) return LoginScreen(auth: auth);
        return StreamBuilder<UserProfile?>(
          stream: repo.watch(user.uid),
          builder: (context, profile) {
            if (profile.hasError) {
              return _Problem(auth: auth);
            }
            if (profile.connectionState == ConnectionState.waiting) {
              return const _Loading();
            }
            final p = profile.data;
            if (p == null) {
              return RoleScreen(user: user, repo: repo, auth: auth);
            }
            return HomePlaceholder(profile: p, auth: auth);
          },
        );
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _Problem extends StatelessWidget {
  const _Problem({required this.auth});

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
            const Text('We could not load your profile.'),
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

class HomePlaceholder extends StatelessWidget {
  const HomePlaceholder({super.key, required this.profile, required this.auth});

  final UserProfile profile;
  final AuthService auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AQUAMET DFI')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, size: 72, color: AppTheme.sea),
              const SizedBox(height: 16),
              Text(
                'Hello, ${profile.name}',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Chip(label: Text('Role: ${profile.role.name}')),
              const SizedBox(height: 8),
              const Text('The ${"role"} home screens come next.'),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: auth.signOut,
                style: FilledButton.styleFrom(minimumSize: const Size(160, 52)),
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
