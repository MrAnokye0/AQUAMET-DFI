import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../auth/auth_service.dart';
import '../../core/app_theme.dart';
import 'profile_repository.dart';

class RoleScreen extends StatefulWidget {
  const RoleScreen({
    super.key,
    required this.user,
    required this.repo,
    required this.auth,
  });

  final User user;
  final ProfileRepository repo;
  final AuthService auth;

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  late final TextEditingController _name;
  UserRole? _role;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.user.displayName ?? '');
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _ready => _role != null && _name.text.trim().isNotEmpty;

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repo.create(
        uid: widget.user.uid,
        name: _name.text,
        email: widget.user.email ?? '',
        role: _role!,
      );
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not save. Check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'Who are you?',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 6),
                const Text('Choose your role. You can change it later with an admin.'),
                const SizedBox(height: 20),
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Your name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 16),
                _RoleCard(
                  icon: Icons.set_meal,
                  color: AppTheme.ocean,
                  title: 'Fisher',
                  text: 'I fish and log my catch',
                  selected: _role == UserRole.fisher,
                  onTap: () => setState(() => _role = UserRole.fisher),
                ),
                _RoleCard(
                  icon: Icons.assignment_turned_in,
                  color: AppTheme.sea,
                  title: 'Agent',
                  text: 'I record and verify for fishers',
                  selected: _role == UserRole.agent,
                  onTap: () => setState(() => _role = UserRole.agent),
                ),
                _RoleCard(
                  icon: Icons.groups,
                  color: AppTheme.amber,
                  title: 'Member',
                  text: 'I follow my community',
                  selected: _role == UserRole.member,
                  onTap: () => setState(() => _role = UserRole.member),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: AppTheme.danger)),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: (_ready && !_busy) ? _save : null,
                  child: _busy
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Continue'),
                ),
                TextButton(
                  onPressed: _busy ? null : widget.auth.signOut,
                  child: const Text('Sign out'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppTheme.ocean : const Color(0xFFE3E8EB),
              width: selected ? 3 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: Colors.white, size: 34),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(text),
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle, color: AppTheme.ocean),
            ],
          ),
        ),
      ),
    );
  }
}