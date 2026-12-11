import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'auth/auth_service.dart';
import 'core/app_theme.dart';
import 'features/auth/email_verification_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/language/language_gate.dart';
import 'features/onboarding/fisher_onboarding_flow.dart';
import 'features/onboarding/fisher_setup_repository.dart';
import 'features/profile/profile_repository.dart';
import 'features/profile/role_screen.dart';
import 'features/profile/avatar_picker_screen.dart';
import 'features/roles/onboarding_placeholder_screen.dart';
import 'features/roles/pending_approval_screen.dart';
import 'features/roles/role_shell.dart';
import 'features/welcome/welcome_screen.dart';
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
        child: LanguageGate(
          childBuilder: (onBackToLanguage) => AuthGate(
            auth: auth,
            repo: repo,
            onBackToLanguage: onBackToLanguage,
          ),
        ),
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.auth,
    required this.repo,
    required this.onBackToLanguage,
  });

  final AuthService auth;
  final ProfileRepository repo;
  final VoidCallback onBackToLanguage;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _verifiedUid;
  bool _showVerifiedScreen = false;
  bool _showWelcome = false;

  void _markVerified(String uid) {
    setState(() {
      _verifiedUid = uid;
      _showVerifiedScreen = true;
    });
  }

  void _continueAfterVerification() {
    setState(() => _showVerifiedScreen = false);
  }

  Future<void> _completeWelcome() async {
    setState(() => _showWelcome = false);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: widget.auth.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _Loading();
        }
        final user = snapshot.data;
        if (user == null) {
          if (_showWelcome) {
            return WelcomeScreen(
              onComplete: _completeWelcome,
              onBack: widget.onBackToLanguage,
            );
          }
          return LoginScreen(
            auth: widget.auth,
            repo: widget.repo,
            onBack: () => setState(() => _showWelcome = true),
          );
        }
        if (_verifiedUid == user.uid && _showVerifiedScreen) {
          return EmailVerifiedScreen(onContinue: _continueAfterVerification);
        }
        if (!user.emailVerified && _verifiedUid != user.uid) {
          return EmailVerificationScreen(
            auth: widget.auth,
            email: user.email ?? '',
            onVerified: () => _markVerified(user.uid),
          );
        }
        return StreamBuilder<UserProfile?>(
          stream: widget.repo.watch(user.uid),
          builder: (context, profile) {
            if (profile.hasError) {
              return _Problem(auth: widget.auth);
            }
            if (profile.connectionState == ConnectionState.waiting) {
              return const _Loading();
            }
            final p = profile.data;
            if (p == null) {
              return RoleScreen(
                user: user,
                repo: widget.repo,
                auth: widget.auth,
              );
            }
            if (!p.onboardingComplete) {
              if (p.role == UserRole.fisher) {
                return FisherOnboardingFlow(
                  uid: user.uid,
                  repository: FisherSetupRepository(),
                  onExit: widget.auth.signOut,
                  onDone: () {},
                );
              }
              return OnboardingPlaceholderScreen(
                profile: p,
                repo: widget.repo,
              );
            }
            if (p.role == UserRole.agent && p.status == 'pending_approval') {
              return PendingApprovalScreen(auth: widget.auth);
            }
            return RoleShell(profile: p, auth: widget.auth);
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

class HomePlaceholder extends StatefulWidget {
  const HomePlaceholder({
    super.key,
    required this.profile,
    required this.auth,
    required this.repo,
  });

  final UserProfile profile;
  final AuthService auth;
  final ProfileRepository repo;

  @override
  State<HomePlaceholder> createState() => _HomePlaceholderState();
}

class _HomePlaceholderState extends State<HomePlaceholder> {
  late String _avatarId = widget.profile.avatarId;
  bool _savingAvatar = false;

  Future<void> _changeAvatar() async {
    if (_savingAvatar) return;
    final selected = await Navigator.of(context).push<ProfileAvatar>(
      MaterialPageRoute(
        builder: (_) => AvatarPickerScreen(initialAvatarId: _avatarId),
      ),
    );
    if (selected == null || !mounted || selected.id == _avatarId) return;

    final previousAvatarId = _avatarId;
    setState(() {
      _avatarId = selected.id;
      _savingAvatar = true;
    });
    try {
      await widget.repo.updateAvatar(
        uid: widget.profile.uid,
        avatarId: selected.id,
      );
    } catch (_) {
      if (mounted) {
        setState(() => _avatarId = previousAvatarId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save your avatar. Try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _savingAvatar = false);
    }
  }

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
              ProfileAvatarMark(
                avatar: ProfileAvatar.fromId(_avatarId),
                size: 84,
              ),
              TextButton.icon(
                onPressed: _savingAvatar ? null : _changeAvatar,
                icon: _savingAvatar
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Change avatar'),
              ),
              const SizedBox(height: 16),
              const Icon(Icons.check_circle, size: 48, color: AppTheme.sea),
              const SizedBox(height: 16),
              Text(
                'Hello, ${widget.profile.name}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Chip(label: Text('Role: ${widget.profile.role.name}')),
              const SizedBox(height: 8),
              const Text('The ${"role"} home screens come next.'),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: widget.auth.signOut,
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
