import 'package:flutter/material.dart';

import '../home/fisher_home_screen.dart' show SafetyStatus;

/// PLACEHOLDER thresholds. Confirm with the fisheries authority and the
/// national weather service before real use. This is a safety decision.
SafetyStatus safetyFor({required double waveM, required double windKmh}) {
  if (waveM >= 2.2 || windKmh >= 35) return SafetyStatus.danger;
  if (waveM >= 1.5 || windKmh >= 25) return SafetyStatus.caution;
  return SafetyStatus.safe;
}

class DayForecast {
  const DayForecast({
    required this.day,
    required this.icon,
    required this.waveM,
    required this.windKmh,
  });

  final String day;
  final IconData icon;
  final double waveM;
  final double windKmh;

  SafetyStatus get safety => safetyFor(waveM: waveM, windKmh: windKmh);
}

class WeatherData {
  const WeatherData({
    required this.tempC,
    required this.condition,
    required this.place,
    required this.waveM,
    required this.windKmh,
    required this.windDir,
    required this.days,
  });

  final int tempC;
  final String condition;
  final String place;
  final double waveM;
  final double windKmh;
  final String windDir;
  final List<DayForecast> days;

  SafetyStatus get safety => safetyFor(waveM: waveM, windKmh: windKmh);

  /// Sample data until the real weather service is connected.
  factory WeatherData.sample() => const WeatherData(
        tempC: 29,
        condition: 'Partly cloudy',
        place: 'Tema coast',
        waveM: 0.8,
        windKmh: 12,
        windDir: 'SW',
        days: [
          DayForecast(day: 'Mon', icon: Icons.wb_sunny, waveM: 0.8, windKmh: 12),
          DayForecast(day: 'Tue', icon: Icons.cloud, waveM: 1.0, windKmh: 15),
          DayForecast(day: 'Wed', icon: Icons.water_drop, waveM: 1.8, windKmh: 28),
          DayForecast(day: 'Thu', icon: Icons.thunderstorm, waveM: 2.6, windKmh: 40),
          DayForecast(day: 'Fri', icon: Icons.cloud, waveM: 1.2, windKmh: 18),
        ],
      );
}