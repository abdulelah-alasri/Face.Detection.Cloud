import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import 'liveness_detection_label_model.dart';
import 'liveness_detection_tutorial_label_model.dart';

enum Language { en, ar }

const String kDefaultFaceLandmarkerTaskUrl =
    'https://storage.googleapis.com/mediapipe-models/face_landmarker/face_landmarker/float16/latest/face_landmarker.task';

class LivenessModelSource {
  const LivenessModelSource({
    required this.fileName,
    this.url = '',
    this.sha256,
  });

  final String fileName;
  final String url;
  final String? sha256;

  String resolvedUrl({bool isFaceDetector = false}) {
    if (url.trim().isNotEmpty) return url.trim();
    if (isFaceDetector) return kDefaultFaceLandmarkerTaskUrl;
    return url.trim();
  }
}

class LivenessModelBundle {
  const LivenessModelBundle({
    this.faceDetector = const LivenessModelSource(
      fileName: 'face_landmarker.task',
    ),
    this.antiSpoof = const LivenessModelSource(
      fileName: 'FaceAntiSpoofing_new.tflite',
    ),
    this.faceNet = const LivenessModelSource(fileName: 'facenet.tflite'),
  });

  final LivenessModelSource faceDetector;
  final LivenessModelSource antiSpoof;
  final LivenessModelSource faceNet;

  List<LivenessModelSource> get all => [faceDetector, antiSpoof, faceNet];
}

const String kDefaultFaceLandmarkerTaskFileName = 'face_landmarker.task';

class LivenessDownloadConfig {
  const LivenessDownloadConfig({
    this.models = const LivenessModelBundle(),
    this.modelsBaseUrl,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(minutes: 2),
    this.retryCount = 2,
  });

  final LivenessModelBundle models;
  final String? modelsBaseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final int retryCount;
}

class LivenessDetectionCloudConfig {
  const LivenessDetectionCloudConfig({
    required this.downloadConfig,
    this.startWithInfoScreen = false,
    this.durationLivenessVerify = 45,
    this.showDurationUiText = false,
    this.useCustomizedLabel = false,
    this.customizedLabel,
    this.useCustomizedTutorialLabel = false,
    this.customizedTutorialLabel,
    this.isEnableMaxBrightness = true,
    this.imageQuality = 100,
    this.cameraResolution = ResolutionPreset.high,
    this.isEnableSnackBar = true,
    this.shuffleListWithSmileLast = true,
    this.showCurrentStep = false,
    this.isDarkMode = true,
    this.language = Language.en,
    this.enableCooldownOnFailure = true,
    this.maxFailedAttempts = 3,
    this.cooldownMinutes = 10,
    this.multipleFacesText,
    this.faceTooFarText,
    this.faceOutsideOvalText,
    this.customWidget,
  }) : assert(
         !useCustomizedLabel || customizedLabel != null,
         'customizedLabel must not be null when useCustomizedLabel is true',
       ),
       assert(
         !useCustomizedTutorialLabel || customizedTutorialLabel != null,
         'customizedTutorialLabel must not be null when useCustomizedTutorialLabel is true',
       );

  final LivenessDownloadConfig downloadConfig;
  final bool startWithInfoScreen;
  final int? durationLivenessVerify;
  final bool showDurationUiText;
  final bool useCustomizedLabel;
  final LivenessDetectionLabelModel? customizedLabel;
  final bool useCustomizedTutorialLabel;
  final LivenessDetectionTutorialLabelModel? customizedTutorialLabel;
  final bool isEnableMaxBrightness;
  final int imageQuality;
  final ResolutionPreset cameraResolution;
  final bool isEnableSnackBar;
  final bool shuffleListWithSmileLast;
  final bool showCurrentStep;
  final bool isDarkMode;
  final Language language;
  final bool enableCooldownOnFailure;
  final int maxFailedAttempts;
  final int cooldownMinutes;
  final String? multipleFacesText;
  final String? faceTooFarText;
  final String? faceOutsideOvalText;
  final Widget? customWidget;

  bool get hasCustomizedLabel =>
      customizedLabel != null &&
      [
        customizedLabel!.blink,
        customizedLabel!.lookUp,
        customizedLabel!.lookDown,
        customizedLabel!.lookLeft,
        customizedLabel!.lookRight,
        customizedLabel!.smile,
      ].any((text) => text != null && text.trim().isNotEmpty);

  bool get shouldUseCustomizedLabel => useCustomizedLabel || hasCustomizedLabel;

  bool get hasCustomizedTutorialLabel =>
      customizedTutorialLabel != null &&
      (customizedTutorialLabel!.instructions.isNotEmpty ||
          (customizedTutorialLabel!.title?.trim().isNotEmpty ?? false) ||
          (customizedTutorialLabel!.startButton?.trim().isNotEmpty ?? false));

  bool get shouldUseCustomizedTutorialLabel =>
      useCustomizedTutorialLabel || hasCustomizedTutorialLabel;
}
