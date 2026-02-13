
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_app/screens/menu_screen.dart';
import 'package:flutter_app/services/audio_manager.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  late VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
    // Auto-transition to menu after 6 seconds (enforced, no skip)
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) _navigateToMenu();
    });
  }

  Future<void> _initializeVideo() async {
    try {
      _controller = VideoPlayerController.asset('assets/video/ThroneForge.mp4');
      await _controller.initialize();
      await _controller.setVolume(1.0);
      
      if (mounted) {
        setState(() {
          _initialized = true;
        });
        await _controller.play();
      }
      
      _controller.addListener(() {
        if (_controller.value.position >= _controller.value.duration) {
           _navigateToMenu();
        }
      });
    } catch (e) {
      debugPrint("Video initialization failed: $e");
      // Fallback to menu immediately on error
      if (mounted) _navigateToMenu();
    }
  }

  void _navigateToMenu() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MenuScreen(),
        transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
        transitionDuration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        // Disable back button during splash
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: _initialized
              ? AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: VideoPlayer(_controller),
                )
              : const CircularProgressIndicator(color: Colors.amber),
        ),
      ),
    );
  }
}
