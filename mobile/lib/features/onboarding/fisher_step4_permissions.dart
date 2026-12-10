import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/app_theme.dart';
import 'onboarding_scaffold.dart';

class PermissionChoices {
  bool location = false;
  bool notifications = false;
  bool offlineData = false;
}

class FisherStep4Permissions extends StatefulWidget {
  const FisherStep4Permissions({
    super.key,
    required this.choices,
    required this.onFinish,
    required this.onBack,
    this.busy = false,
    this.error,
  });

  final PermissionChoices choices;
  final VoidCallback onFinish;
  final VoidCallback onBack;
  final bool busy;
  final String? error;

  @override
  State<FisherStep4Permissions> createState() => _FisherStep4PermissionsState();
}

class _FisherStep4PermissionsState extends State<FisherStep4Permissions> {
  Future<void> _setLocation(bool on) async {
    if (!on) return setState(() => widget.choices.location = false);
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    final granted = permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
    if (!mounted) return;
    setState(() => widget.choices.location = granted);
    if (!granted) {
      _explain('Location is off. You can turn it on in phone settings.');
    }
  }

  Future<void> _setNotifications(bool on) async {
    // Real notification permission is requested later, when alerts are built.
    setState(() => widget.choices.notifications = on);
  }

  void _explain(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.choices;
    return OnboardingScaffold(
      title: 'Allow access',
      step: 4,
      totalSteps: 4,
      nextLabel: 'Finish',
      busy: widget.busy,
      onBack: widget.onBack,
      onNext: widget.onFinish,
      child: Column(
        children: [
          _PermissionRow(
            icon: Icons.place,
            color: const Color(0xFFD6E8F2),
            title: 'Location',
            text: 'Save where you fish and warn you near danger zones',
            value: c.location,
            onChanged: _setLocation,
          ),
          const SizedBox(height: 12),
          _PermissionRow(
            icon: Icons.notifications_active,
            color: const Color(0xFFFBEFD8),
            title: 'Notifications',
            text: 'Safety, weather and announcement alerts',
            value: c.notifications,
            onChanged: _setNotifications,
          ),
          const SizedBox(height: 12),
          _PermissionRow(
            icon: Icons.download,
            color: const Color(0xFFE4F2D0),
            title: 'Offline data',
            text: 'Maps and fish list, 120 MB',
            value: c.offlineData,
            onChanged: (v) => setState(() => c.offlineData = v),
          ),
          if (widget.error != null) ...[
            const SizedBox(height: 16),
            Text(widget.error!, style: const TextStyle(color: AppTheme.danger)),
          ],
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.text,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String text;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withValues(alpha: 0.08),
            blurRadius: 24,
            spreadRadius: -8,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppTheme.navy),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                Text(text, style: const TextStyle(fontSize: 13, color: Color(0xFF4A6272))),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppTheme.sea,
          ),
        ],
      ),
    );
  }
}