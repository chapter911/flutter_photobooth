import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';
import 'package:camera/camera.dart';
import 'providers/booth_provider.dart';
import 'utils/theme.dart';
import 'screens/welcome_screen.dart';
import 'screens/frame_selection_screen.dart';
import 'screens/shooting_screen.dart';
import 'screens/result_screen.dart';
import 'screens/end_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Window Manager
  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    size: Size(1280, 720), // Default size
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden, // Hides title bar
    windowButtonVisibility: false, // Hides buttons
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
    await windowManager.setFullScreen(true); // Kiosk mode
  });

  // Initialize Cameras
  // We try catch because on some environments it might fail if no camera
  List<CameraDescription> cameras = [];
  try {
    cameras = await availableCameras();
  } catch (e) {
    debugPrint('Error getting cameras: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => BoothProvider()..setCameras(cameras),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Photobooth',
      theme: AppTheme.darkTheme,
      home: const MainContainer(),
    );
  }
}

class MainContainer extends StatelessWidget {
  const MainContainer({super.key});

  @override
  Widget build(BuildContext context) {
    final currentStep = context.watch<BoothProvider>().currentStep;

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _buildScreen(currentStep),
      ),
    );
  }

  Widget _buildScreen(AppStep step) {
    switch (step) {
      case AppStep.welcome:
        return const WelcomeScreen();
      case AppStep.frameSelection:
        return const FrameSelectionScreen();
      case AppStep.shooting:
        return const ShootingScreen();
      case AppStep.result:
        return const ResultScreen();
      case AppStep.end:
        return const EndScreen();
    }
  }
}
