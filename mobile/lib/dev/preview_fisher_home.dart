import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../features/home/fisher_home_screen.dart';

void main() => runApp(const _Preview());

class _Preview extends StatefulWidget {
  const _Preview();

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  int _status = 0;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Stack(
        children: [
          FisherHomeScreen(
            name: 'Kofi Mensah',
            safety: SafetyStatus.values[_status],
            pendingRecords: 6,
            unreadAnnouncements: 3,
            currentIndex: _tab,
            onTab: (i) => setState(() => _tab = i),
            onTile: (id) => debugPrint('Tile: $id'),
            onLogCatch: () => debugPrint('Log catch'),
            onSos: () => debugPrint('SOS'),
          ),
          Positioned(
            right: 12,
            top: 90,
            child: Material(
              color: Colors.transparent,
              child: FilledButton(
                onPressed: () => setState(
                  () => _status = (_status + 1) % SafetyStatus.values.length,
                ),
                child: const Text('Change status'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}