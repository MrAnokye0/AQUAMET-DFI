import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../shared/widgets.dart';
import '../home/fisher_home_screen.dart' show SafetyStatus;
import 'weather_data.dart';

Color _colorFor(SafetyStatus s) => switch (s) {
      SafetyStatus.safe => AppTheme.sea,
      SafetyStatus.caution => AppTheme.amber,
      SafetyStatus.danger => AppTheme.danger,
    };

class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key, required this.data});

  final WeatherData data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.sand,
      body: SingleChildScrollView(
        child: Column(
          children: [
            WaveHero(
              bottomPadding: 70,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Semantics(
                        button: true,
                        label: 'Back',
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: Color(0x33FFFFFF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_back, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Weather',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '${data.tempC}°',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 76,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${data.condition} · ${data.place}',
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _Stat(
                          icon: Icons.waves,
                          color: AppTheme.ocean,
                          value: '${data.waveM.toStringAsFixed(1)} m',
                          label: 'Waves',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Stat(
                          icon: Icons.air,
                          color: const Color(0xFF8E7CC3),
                          value: '${data.windKmh.round()} km/h',
                          label: 'Wind',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Stat(
                          icon: Icons.explore,
                          color: AppTheme.amber,
                          value: data.windDir,
                          label: 'Direction',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _SafeCard(status: data.safety),
                  const SizedBox(height: 22),
                  const Text(
                    'Next 5 days',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (var i = 0; i < data.days.length; i++) ...[
                        Expanded(child: _DayCard(day: data.days[i])),
                        if (i < data.days.length - 1) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Forecast shown here is a sample. Live weather is connected in a later step.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF4A6272)),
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

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: Column(
        children: [
          Icon(icon, size: 28, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF4A6272)),
          ),
        ],
      ),
    );
  }
}

class _SafeCard extends StatelessWidget {
  const _SafeCard({required this.status});

  final SafetyStatus status;

  @override
  Widget build(BuildContext context) {
    final answer = switch (status) {
      SafetyStatus.safe => 'Yes – safe',
      SafetyStatus.caution => 'Be careful',
      SafetyStatus.danger => 'No – stay on shore',
    };
    return Semantics(
      label: 'Safe to go out? $answer',
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: status.colors),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Icon(status.icon, size: 40, color: status.textColor),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Safe to go out?',
                    style: TextStyle(fontSize: 13, color: status.textColor),
                  ),
                  Text(
                    answer,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: status.textColor,
                    ),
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

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day});

  final DayForecast day;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${day.day}: waves ${day.waveM} metres, ${day.safety.title}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 10),
              width: double.infinity,
              child: Column(
                children: [
                  Text(
                    day.day,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Icon(day.icon, size: 24, color: AppTheme.ocean),
                  const SizedBox(height: 6),
                  Text(
                    '${day.waveM.toStringAsFixed(1)} m',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF4A6272)),
                  ),
                ],
              ),
            ),
            Container(height: 5, color: _colorFor(day.safety)),
          ],
        ),
      ),
    );
  }
}