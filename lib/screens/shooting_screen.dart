import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/booth_provider.dart';

class ShootingScreen extends StatefulWidget {
  const ShootingScreen({super.key});

  @override
  State<ShootingScreen> createState() => _ShootingScreenState();
}

class _ShootingScreenState extends State<ShootingScreen> {
  CameraController? _controller;
  int _countdown = 0;
  bool _isShooting = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCamera();
    });
  }

  Future<void> _initializeCamera() async {
    final cameras = context.read<BoothProvider>().cameras;
    if (cameras.isEmpty) {
      setState(() => _statusMessage = "No camera found");
      return;
    }

    // Use the first camera, preferably front if available (common for photobooth, though usually it's a dedicated webcam which might be 'back' conceptually)
    // Actually, usually 0 is default web cam.
    final camera = cameras.first;

    _controller = CameraController(
      camera,
      ResolutionPreset.max,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      if (!mounted) return;
      setState(() {});
      _startPhotoSequence();
    } catch (e) {
      debugPrint('Error accessing camera: $e');
      setState(() => _statusMessage = "Error accessing camera");
    }
  }

  Future<void> _startPhotoSequence() async {
    final provider = context.read<BoothProvider>();
    final targetCount = provider.selectedFrame?.slotCount ?? 4;

    // Slight delay before starting
    await Future.delayed(const Duration(seconds: 1));

    for (int i = 0; i < targetCount; i++) {
      if (!mounted) return;

      setState(() {
        _statusMessage = "Get Ready for Photo ${i + 1}/$targetCount";
      });

      // Countdown
      for (int count = 3; count > 0; count--) {
        if (!mounted) return;
        setState(() {
          _countdown = count;
        });
        await Future.delayed(const Duration(seconds: 1));
      }

      if (!mounted) return;
      setState(() {
        _countdown = 0;
        _isShooting = true;
      });

      // Flash effect
      // await Future.delayed(const Duration(milliseconds: 100));

      try {
        final xFile = await _controller!.takePicture();
        provider.addPhoto(xFile);
      } catch (e) {
        debugPrint("Error taking picture: $e");
      }

      if (!mounted) return;
      setState(() {
        _isShooting = false;
      });

      // Brief review/break
      if (i < targetCount - 1) {
        setState(() {
          _statusMessage = "Nice!";
        });
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    if (mounted) {
      provider.finishShooting();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            _statusMessage ?? 'Loading Camera...',
            style: const TextStyle(color: Colors.white, fontSize: 24),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera Preview
          Center(
            child: AspectRatio(
              aspectRatio: _controller!.value.aspectRatio,
              child: CameraPreview(_controller!),
            ),
          ),

          // Overlays
          if (_countdown > 0)
            Center(
              child:
                  Text(
                        '$_countdown',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 200,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              blurRadius: 20,
                              color: Colors.black,
                              offset: Offset(0, 0),
                            ),
                          ],
                        ),
                      )
                      .animate(key: ValueKey(_countdown))
                      .scale(duration: 500.ms, curve: Curves.easeInOut),
            ),

          if (_statusMessage != null && _countdown == 0)
            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _statusMessage!,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),

          // White flash overlay
          if (_isShooting)
            Container(color: Colors.white).animate().fadeOut(duration: 200.ms),
        ],
      ),
    );
  }
}
