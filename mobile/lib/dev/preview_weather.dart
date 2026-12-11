import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../features/weather/weather_data.dart';
import '../features/weather/weather_screen.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: WeatherScreen(data: WeatherData.sample()),
    ),
  );
}