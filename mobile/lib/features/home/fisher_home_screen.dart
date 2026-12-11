import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../shared/widgets.dart';

enum SafetyStatus {
  safe(
    'Safe to go out',
    'Good conditions until 4 pm',
    Icons.check_circle,
    [Color(0xFFA2D857), Color(0xFF74B232)],
    AppTheme.navy,
  ),
  caution(
    'Be careful today',
    'Check the waves before you leave',
    Icons.warning_amber_rounded,
    [Color(0xFFF2B25C), Color(0xFFD9921C)],
    AppTheme.navy,
  ),
  danger(
    'Do not go out',
    'Storm warning in force',
    Icons.dangerous,
    [Color(0xFFE25A5A), Color(0xFFB83232)],
    Colors.white,
  );

  const SafetyStatus(this.title, this.detail, this.icon, this.colors, this.textColor);

  final String title;
  final String detail;
  final IconData icon;
  final List<Color> colors;
  final Color textColor;
}

String greetingFor(DateTime now) {
  if (now.hour < 12) return 'Good morning';
  if (now.hour < 17) return 'Good afternoon';
  return 'Good evening';
}

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}

/// Fisher home. Data is passed in so the screen can be tested on its own.
class FisherHomeScreen extends StatelessWidget {
  const FisherHomeScreen({
    super.key,
    required this.name,
    this.landingSiteName,
    this.safety = SafetyStatus.safe,
    this.pendingRecords = 0,
    this.unreadAnnouncements = 0,
    this.weatherSummary = '29°C · Partly cloudy',
    this.seaSummary = 'Waves 0.8 m · Wind 12 km/h SW',
    this.currentIndex = 0,
    this.onTab,
    this.onLogCatch,
    this.onSos,
    this.onTile,
    this.onWeather,
    this.showNavigationBar = true,
  });

  final String name;
  final String? landingSiteName;
  final SafetyStatus safety;
  final int pendingRecords;
  final int unreadAnnouncements;
  final String weatherSummary;
  final String seaSummary;
  final int currentIndex;
  final ValueChanged<int>? onTab;
  final VoidCallback? onLogCatch;
  final VoidCallback? onSos;

  /// One of: danger, canoe, news, history.
  final ValueChanged<String>? onTile;
  final VoidCallback? onWeather;
  final bool showNavigationBar;

  void _soon(BuildContext context, String what) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$what comes in a later step')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.sand,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _Hero(
              name: name,
              landingSiteName: landingSiteName,
              pendingRecords: pendingRecords,
              weatherSummary: weatherSummary,
              seaSummary: seaSummary,
              onSpeaker: () => _soon(context, 'Voice hints'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GestureDetector(
                    onTap: onWeather ?? () => _soon(context, 'Weather'),
                    child: _SafetyCard(status: safety),
                  ),,
                  const SizedBox(height: 14),
                  BigButton(
                    label: 'Log catch',
                    icon: Icons.set_meal,
                    style: BigButtonStyle.green,
                    height: 76,
                    onPressed: onLogCatch ?? () => _soon(context, 'Log catch'),
                  ),
                  const SizedBox(height: 14),
                  BigButton(
                    label: 'Emergency SOS · hold 3 seconds',
                    icon: Icons.emergency,
                    style: BigButtonStyle.danger,
                    height: 56,
                    onPressed: onSos ?? () => _soon(context, 'SOS'),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _Tile(
                          label: 'Danger zones',
                          icon: Icons.warning_amber_rounded,
                          tint: const Color(0xFFFADADA),
                          iconColor: AppTheme.danger,
                          onTap: () => (onTile ?? (_) => _soon(context, 'Danger zones'))('danger'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Tile(
                          label: 'My canoe',
                          icon: Icons.directions_boat,
                          tint: const Color(0xFFD6E8F2),
                          onTap: () => (onTile ?? (_) => _soon(context, 'My canoe'))('canoe'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _Tile(
                          label: 'Announcements',
                          icon: Icons.campaign,
                          tint: const Color(0xFFFBEFD8),
                          iconColor: AppTheme.amber,
                          badge: unreadAnnouncements,
                          onTap: () => (onTile ?? (_) => _soon(context, 'Announcements'))('news'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Tile(
                          label: 'History',
                          icon: Icons.history,
                          tint: const Color(0xFFE4F2D0),
                          onTap: () => (onTile ?? (_) => _soon(context, 'History'))('history'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: showNavigationBar
          ? NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTab ?? (_) {},
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFEAF3F8),
        height: 72,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppTheme.ocean),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.set_meal_outlined),
            selectedIcon: Icon(Icons.set_meal, color: AppTheme.ocean),
            label: 'Log',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map, color: AppTheme.ocean),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppTheme.ocean),
            label: 'Me',
          ),
        ],
            )
          : null,
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.name,
    required this.landingSiteName,
    required this.pendingRecords,
    required this.weatherSummary,
    required this.seaSummary,
    required this.onSpeaker,
  });

  final String name;
  final String? landingSiteName;
  final int pendingRecords;
  final String weatherSummary;
  final String seaSummary;
  final VoidCallback onSpeaker;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        Positioned.fill(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppTheme.navy, AppTheme.ocean, Color(0xFF6FBFD6)],
                    stops: [0, 0.58, 1],
                  ),
                ),
              ),
              // Real photo, if you add assets/images/home_hero.jpg
              Image.asset(
                'assets/images/home_hero.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.navy.withValues(alpha: 0.75),
                      AppTheme.ocean.withValues(alpha: 0.35),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(22, top + 16, 22, 64),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFF9AD14F), Color(0xFF5FA12A)],
                      ),
                    ),
                    child: Text(
                      initialsOf(name),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: AppTheme.navy,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          greetingFor(DateTime.now()),
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (landingSiteName != null &&
                            landingSiteName!.trim().isNotEmpty)
                          Text(
                            landingSiteName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Read aloud',
                    child: InkWell(
                      onTap: onSpeaker,
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Color(0x33FFFFFF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.volume_up, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              pendingRecords == 0
                  ? const SyncChip(state: SyncState.synced)
                  : SyncChip(
                      state: SyncState.offline,
                      label: 'Offline – $pendingRecords records waiting to sync',
                    ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.wb_sunny, size: 44, color: Color(0xFFF2A03D)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          weatherSummary,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          seaSummary,
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Positioned(
          left: 0,
          right: 0,
          bottom: -1,
          height: 44,
          child: CustomPaint(painter: _HomeWave(AppTheme.sand)),
        ),
      ],
    );
  }
}

class _HomeWave extends CustomPainter {
  const _HomeWave(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h * .5)
      ..quadraticBezierTo(w * .125, 0, w * .25, h * .5)
      ..quadraticBezierTo(w * .375, h, w * .5, h * .5)
      ..quadraticBezierTo(w * .625, 0, w * .75, h * .5)
      ..quadraticBezierTo(w * .875, h, w, h * .5)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HomeWave oldDelegate) => oldDelegate.color != color;
}

class _SafetyCard extends StatelessWidget {
  const _SafetyCard({required this.status});

  final SafetyStatus status;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${status.title}. ${status.detail}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: status.colors),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: AppTheme.navy.withValues(alpha: 0.18),
              blurRadius: 24,
              spreadRadius: -8,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(status.icon, size: 36, color: status.textColor),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.title,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: status.textColor,
                    ),
                  ),
                  Text(
                    status.detail,
                    style: TextStyle(fontSize: 13, color: status.textColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.icon,
    required this.tint,
    required this.onTap,
    this.iconColor,
    this.badge = 0,
  });

  final String label;
  final IconData icon;
  final Color tint;
  final Color? iconColor;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: badge > 0 ? '$label, $badge new' : label,
      child: AppCard(
        onTap: onTap,
        child: SizedBox(
          height: 88,
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconTile(icon: icon, color: tint, iconColor: iconColor),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navy,
                    ),
                  ),
                ],
              ),
              if (badge > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppTheme.danger,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$badge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}