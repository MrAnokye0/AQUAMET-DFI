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
  bool _showErrors = false;

  Future<void> _setLocation(bool on) async {
    if (!on) {
      setState(() => widget.choices.location = false);
      return;
    }
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      final granted = permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
      if (!mounted) return;
      setState(() => widget.choices.location = granted);
      if (!granted) {
        final forever = permission == LocationPermission.deniedForever;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Location is off. Turn it on in phone settings.'),
            action: forever
                ? SnackBarAction(
                    label: 'Settings',
                    onPressed: () {
                      Geolocator.openAppSettings();
                    },
                  )
                : null,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not check location permission.')),
      );
    }
  }

  void _setNotifications(bool on) {
    // The real notification permission is requested when alerts are built.
    setState(() => widget.choices.notifications = on);
  }

  void _tryFinish() {
    final c = widget.choices;
    if (!c.location || !c.notifications) {
      setState(() => _showErrors = true);
      return;
    }
    widget.onFinish();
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
      busyLabel: 'Saving...',
      onBack: widget.onBack,
      onNext: _tryFinish,
      child: Column(
        children: [
          _PermissionRow(
            icon: Icons.place,
            color: const Color(0xFFD6E8F2),
            title: 'Location *',
            text: 'Save where you fish and warn you near danger zones',
            value: c.location,
            error: _showErrors && !c.location,
            onChanged: _setLocation,
          ),
          const SizedBox(height: 12),
          _PermissionRow(
            icon: Icons.notifications_active,
            color: const Color(0xFFFBEFD8),
            title: 'Notifications *',
            text: 'Safety, weather and announcement alerts',
            value: c.notifications,
            error: _showErrors && !c.notifications,
            onChanged: _setNotifications,
          ),
          const SizedBox(height: 12),
          _PermissionRow(
            icon: Icons.download,
            color: const Color(0xFFE4F2D0),
            title: 'Offline data',
            text: 'Maps and fish list, 120 MB (optional)',
            value: c.offlineData,
            error: false,
            onChanged: (v) => setState(() => c.offlineData = v),
          ),
          if (_showErrors && (!c.location || !c.notifications)) ...[
            const SizedBox(height: 16),
            const Text(
              'Turn on Location and Notifications to continue. They keep you safe at sea.',
              style: TextStyle(color: AppTheme.danger),
            ),
          ],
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
    required this.error,
    required this.onChanged,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String text;
  final bool value;
  final bool error;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: error ? Border.all(color: AppTheme.danger, width: 2) : null,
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
                Text(
                  text,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF4A6272)),
                ),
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