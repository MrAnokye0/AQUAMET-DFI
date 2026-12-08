import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.child});

  final Widget child;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final VideoPlayerController _controller;
  Timer? _fallbackTimer;
  Future<void>? _disposeFuture;
  bool _isInitialized = false;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(
      'assets/dfi_ocean_reveal_professional.mp4',
    );
    _fallbackTimer = Timer(const Duration(seconds: 10), () {
      debugPrint('Splash video initialization timed out; continuing to app.');
      _finish();
    });
    _initializeAndPlay();
  }

  Future<void> _initializeAndPlay() async {
    try {
      await _controller.initialize();
      if (!mounted || _isFinished) return;

      _fallbackTimer?.cancel();
      final duration = _controller.value.duration;
      _fallbackTimer = Timer(
        duration > Duration.zero
            ? duration + const Duration(seconds: 2)
            : const Duration(seconds: 10),
        () {
          debugPrint(
            'Splash video did not complete in time; continuing to app.',
          );
          _finish();
        },
      );
      _controller.addListener(_handleVideoUpdate);
      setState(() => _isInitialized = true);
      await _controller.play();
    } catch (error, stackTrace) {
      debugPrint('Splash video failed: $error\n$stackTrace');
      _finish();
    }
  }

  void _handleVideoUpdate() {
    final value = _controller.value;
    if (value.hasError) {
      debugPrint('Splash video playback failed: ${value.errorDescription}');
      _finish();
      return;
    }
    if (value.isInitialized &&
        value.duration > Duration.zero &&
        value.position >= value.duration) {
      _finish();
    }
  }

  void _finish() {
    if (!mounted || _isFinished) return;
    _isFinished = true;
    _fallbackTimer?.cancel();
    _controller.removeListener(_handleVideoUpdate);
    _disposeController();
    setState(() {});
  }

  void _disposeController() {
    _disposeFuture ??= _controller.dispose();
    unawaited(
      _disposeFuture!.catchError((Object error, StackTrace stackTrace) {
        debugPrint('Failed to dispose splash video: $error\n$stackTrace');
      }),
    );
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _controller.removeListener(_handleVideoUpdate);
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isFinished) return widget.child;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: _isInitialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              )
            : const CircularProgressIndicator(color: Color(0xFF136A95)),
      ),
    );
  }
}
