import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../models/frame_model.dart';

enum AppStep { welcome, frameSelection, shooting, result, end }

class BoothProvider extends ChangeNotifier {
  AppStep _currentStep = AppStep.welcome;
  FrameModel? _selectedFrame;
  final List<XFile> _capturedPhotos = [];
  List<CameraDescription> _cameras = [];

  // Hardcoded Frames
  final List<FrameModel> _frames = [
    FrameModel(id: '1', path: 'assets/frames/frame1.png', slotCount: 4),
    // Can add more placeholders if they exist
  ];

  AppStep get currentStep => _currentStep;
  List<FrameModel> get frames => _frames;
  FrameModel? get selectedFrame => _selectedFrame;
  List<XFile> get capturedPhotos => _capturedPhotos;
  List<CameraDescription> get cameras => _cameras;

  void setCameras(List<CameraDescription> cameras) {
    _cameras = cameras;
    notifyListeners();
  }

  void startSession() {
    _currentStep = AppStep.frameSelection;
    _capturedPhotos.clear();
    _selectedFrame = null;
    notifyListeners();
  }

  void selectFrame(FrameModel frame) {
    _selectedFrame = frame;
    _currentStep = AppStep.shooting;
    notifyListeners();
  }

  void addPhoto(XFile photo) {
    _capturedPhotos.add(photo);
    notifyListeners();
  }

  void finishShooting() {
    _currentStep = AppStep.result;
    notifyListeners();
  }

  void resetSession() {
    _currentStep = AppStep.welcome;
    _capturedPhotos.clear();
    _selectedFrame = null;
    notifyListeners();
  }

  void goToEndScreen() {
    _currentStep = AppStep.end;
    notifyListeners();
    // Auto reset is handled in UI with timer
  }
}
