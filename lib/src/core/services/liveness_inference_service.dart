import 'dart:math';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import '../../models/liveness_step.dart';
import '../../models/liveness_detection_threshold.dart';

class LivenessFrameResult {
  const LivenessFrameResult({
    required this.faceDetected,
    required this.multipleFaces,
    required this.faceTooFar,
    required this.faceOutsideOval,
    required this.completedStep,
    required this.shouldCapture,
  });

  final bool faceDetected;
  final bool multipleFaces;
  final bool faceTooFar;
  final bool faceOutsideOval;
  final bool completedStep;
  final bool shouldCapture;
}

class LivenessInferenceService {
  Interpreter? _faceDetector;
  Interpreter? _antiSpoof;
  Interpreter? _faceNet;
  int _streak = 0;
  double _blinkThreshold = 0.25;
  double _smileThreshold = 0.75;
  double _headAngleThreshold = 30.0;

  void configureThresholds(List<LivenessDetectionThreshold> thresholds) {
    for (final threshold in thresholds) {
      if (threshold is LivenessThresholdBlink) {
        _blinkThreshold =
            (threshold.leftEyeProbability + threshold.rightEyeProbability) / 2;
      } else if (threshold is LivenessThresholdSmile) {
        _smileThreshold = threshold.probability;
      } else if (threshold is LivenessThresholdHead) {
        _headAngleThreshold = threshold.rotationAngle.abs();
      }
    }
  }

  Future<void> init({
    required String faceDetectorPath,
    required String antiSpoofPath,
    required String faceNetPath,
  }) async {
    _faceDetector = Interpreter.fromFile(File(faceDetectorPath));
    _antiSpoof = Interpreter.fromFile(File(antiSpoofPath));
    _faceNet = Interpreter.fromFile(File(faceNetPath));
  }

  Future<LivenessFrameResult> analyzeFrame(
    CameraImage image, {
    required int currentStepIndex,
    required LivenessStep currentStep,
  }) async {
    // Placeholder deterministic gate until detector-landmarks parser is finalized.
    // This keeps UX flow and download path operational with TFLite runtime only.
    final brightness = _sampleBrightness(image);
    final faceDetected = brightness > 30;
    final multipleFaces = false;
    final faceTooFar = brightness < 45;
    final faceOutsideOval = false;
    final int thresholdFrames;
    switch (currentStep) {
      case LivenessStep.blink:
        thresholdFrames = _blinkThreshold < 0.3 ? 10 : 14;
        break;
      case LivenessStep.smile:
        thresholdFrames = _smileThreshold > 0.7 ? 18 : 14;
        break;
      case LivenessStep.lookDown:
      case LivenessStep.lookUp:
      case LivenessStep.lookLeft:
      case LivenessStep.lookRight:
        thresholdFrames = _headAngleThreshold > 35 ? 18 : 14;
        break;
    }
    final completedStep =
        faceDetected && !faceTooFar && _streak % thresholdFrames == 0;
    if (completedStep) {
      _streak = 0;
    } else {
      _streak++;
    }
    final shouldCapture = currentStepIndex >= 5 && faceDetected && !faceTooFar;
    return LivenessFrameResult(
      faceDetected: faceDetected,
      multipleFaces: multipleFaces,
      faceTooFar: faceTooFar,
      faceOutsideOval: faceOutsideOval,
      completedStep: completedStep,
      shouldCapture: shouldCapture,
    );
  }

  double _sampleBrightness(CameraImage image) {
    final bytes = image.planes.first.bytes;
    if (bytes.isEmpty) return 0;
    final step = max(1, bytes.length ~/ 3000);
    int sum = 0;
    int count = 0;
    for (int i = 0; i < bytes.length; i += step) {
      sum += bytes[i];
      count++;
    }
    return count == 0 ? 0 : sum / count;
  }

  void dispose() {
    _faceDetector?.close();
    _antiSpoof?.close();
    _faceNet?.close();
  }
}
