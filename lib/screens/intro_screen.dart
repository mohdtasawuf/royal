
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_app/screens/menu_screen.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  late VideoPlayerController _controller;
  bool _initialized = false;
  int _currentVideoIndex = 0;

  final List<String> _videos = [
    'assets/video/ThroneForge.mp4',
    'assets/video/king.mp4',
  ];

  @override
  void initState() {
    super.initState();
    _initializeVideo(_videos[0]);
  }

  Future<void> _initializeVideo(String asset) async {
    _controller = VideoPlayerController.asset(asset);
    
    try {
      await _controller.initialize();
      await _controller.setVolume(1.0);
      
      if (mounted) {
        setState(() {
          _initialized = true;
        });
        await _controller.play();
      }
      
      _controller.addListener(_checkVideoEnd);
    } catch (e) {
      debugPrint("Video initialization failed for $asset: $e");
      _onVideoComplete();
    }
  }

  void _checkVideoEnd() {
    if (_controller.value.position >= _controller.value.duration) {
      _onVideoComplete();
    }
  }

  void _onVideoComplete() {
    _controller.removeListener(_checkVideoEnd);
    
    if (_currentVideoIndex < _videos.length - 1) {
      // Play next video
      _controller.dispose();
      setState(() {
        _initialized = false;
        _currentVideoIndex++;
      });
      _initializeVideo(_videos[_currentVideoIndex]);
    } else {
      // End of sequence
      _navigateToMenu();
    }
  }

  void _onSkip() {
    if (_currentVideoIndex == 1) {
      // Allow skip only for King video
      _navigateToMenu();
    }
  }

  void _navigateToMenu() {
    if (!mounted) return;
    _controller.pause();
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
      child: Scaffold(
        backgroundColor: Colors.black,
        body: GestureDetector(
          onTap: _onSkip,
          child: Stack(
            children: [
              Center(
                child: _initialized
                    ? AspectRatio(
                        aspectRatio: _controller.value.aspectRatio,
                        child: VideoPlayer(_controller),
                      )
                    : const CircularProgressIndicator(color: Colors.amber),
              ),
              if (_initialized && _currentVideoIndex == 1)
                Positioned(
                  bottom: 50,
                  right: 30,
                  child: TextButton(
                    onPressed: _onSkip,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.black45,
                    ),
                    child: const Text('SKIP >>'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
