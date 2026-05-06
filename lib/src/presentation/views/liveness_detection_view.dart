import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/services/liveness_inference_service.dart';
import '../../models/liveness_detection_cloud_config.dart';
import '../../models/liveness_step.dart';

typedef _StepItem = ({LivenessStep step, String title});

class LivenessDetectionView extends StatefulWidget {
  const LivenessDetectionView({
    super.key,
    required this.config,
    required this.inferenceService,
  });

  final LivenessDetectionCloudConfig config;
  final LivenessInferenceService inferenceService;

  @override
  State<LivenessDetectionView> createState() => _LivenessDetectionViewState();
}

class _LivenessDetectionViewState extends State<LivenessDetectionView> {
  CameraController? _controller;
  Timer? _timeoutTimer;
  bool _busy = false;
  int _stepIndex = 0;
  bool _faceDetected = false;
  bool _multipleFaces = false;
  bool _faceTooFar = false;
  bool _faceOutsideOval = false;

  late final List<_StepItem> _steps;

  @override
  void initState() {
    super.initState();
    _steps = _buildSteps();
    _initCamera();
    _timeoutTimer = Timer(
      Duration(seconds: widget.config.durationLivenessVerify ?? 45),
      () {
        if (mounted) Navigator.of(context).pop(null);
      },
    );
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    final front = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );
    _controller = CameraController(
      front,
      widget.config.cameraResolution,
      enableAudio: false,
      imageFormatGroup: Platform.isIOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.yuv420,
    );
    await _controller!.initialize();
    await _controller!.startImageStream(_onImage);
    if (mounted) setState(() {});
  }

  Future<void> _onImage(CameraImage image) async {
    if (_busy || !mounted) return;
    _busy = true;
    try {
      final result = await widget.inferenceService.analyzeFrame(
        image,
        currentStepIndex: _stepIndex,
        currentStep: _steps[_stepIndex].step,
      );
      if (!mounted) return;
      setState(() {
        _faceDetected = result.faceDetected;
        _multipleFaces = result.multipleFaces;
        _faceTooFar = result.faceTooFar;
        _faceOutsideOval = result.faceOutsideOval;
      });
      if (result.completedStep) {
        if (_stepIndex < _steps.length - 1) {
          setState(() => _stepIndex++);
        } else if (result.shouldCapture) {
          await _captureAndFinish();
        }
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _captureAndFinish() async {
    final controller = _controller;
    if (controller == null) return;
    await controller.stopImageStream();
    final file = await controller.takePicture();
    final docs = await getApplicationDocumentsDirectory();
    final out = File('${docs.path}/face_detection_cloud_result.jpg');
    await out.writeAsBytes(await file.readAsBytes());
    if (mounted) Navigator.of(context).pop(out.path);
  }

  String _statusText() {
    if (_multipleFaces) {
      return widget.config.multipleFacesText?.trim().isNotEmpty == true
          ? widget.config.multipleFacesText!.trim()
          : 'Multiple faces detected';
    }
    if (_faceTooFar) {
      return widget.config.faceTooFarText?.trim().isNotEmpty == true
          ? widget.config.faceTooFarText!.trim()
          : 'Move closer to camera';
    }
    if (_faceOutsideOval) {
      return widget.config.faceOutsideOvalText?.trim().isNotEmpty == true
          ? widget.config.faceOutsideOvalText!.trim()
          : 'Place face inside oval';
    }
    return _faceDetected ? 'Face detected' : 'Face not detected';
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    final progress = (_stepIndex + 1) / _steps.length;
    if (c == null || !c.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: widget.config.isDarkMode ? Colors.black : Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: ClipOval(
                child: SizedBox(
                  width: 320,
                  height: 410,
                  child: CameraPreview(c),
                ),
              ),
            ),
            Center(
              child: SizedBox(
                width: 330,
                height: 420,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 32,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _statusText(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (widget.config.showCurrentStep)
                    Text(
                      _steps[_stepIndex].title,
                      style: const TextStyle(color: Colors.white),
                    ),
                  Text(
                    'Step ${_stepIndex + 1}/${_steps.length}',
                    style: TextStyle(
                      color: widget.config.isDarkMode
                          ? Colors.white
                          : Colors.black,
                    ),
                  ),
                  if (widget.config.customWidget != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: widget.config.customWidget!,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_StepItem> _buildSteps() {
    final customized = widget.config.customizedLabel;
    final base = <_StepItem>[
      (
        step: LivenessStep.blink,
        title: customized?.blink?.trim().isNotEmpty == true
            ? customized!.blink!.trim()
            : 'Blink 2-3 Times',
      ),
      (
        step: LivenessStep.lookUp,
        title: customized?.lookUp?.trim().isNotEmpty == true
            ? customized!.lookUp!.trim()
            : 'Look UP',
      ),
      (
        step: LivenessStep.lookDown,
        title: customized?.lookDown?.trim().isNotEmpty == true
            ? customized!.lookDown!.trim()
            : 'Look DOWN',
      ),
      (
        step: LivenessStep.lookRight,
        title: customized?.lookRight?.trim().isNotEmpty == true
            ? customized!.lookRight!.trim()
            : 'Look RIGHT',
      ),
      (
        step: LivenessStep.lookLeft,
        title: customized?.lookLeft?.trim().isNotEmpty == true
            ? customized!.lookLeft!.trim()
            : 'Look LEFT',
      ),
      (
        step: LivenessStep.smile,
        title: customized?.smile?.trim().isNotEmpty == true
            ? customized!.smile!.trim()
            : 'Smile',
      ),
    ];

    if (widget.config.shuffleListWithSmileLast) {
      base.removeWhere((e) => e.step == LivenessStep.smile);
      base.shuffle();
      final smileItem = (
        step: LivenessStep.smile,
        title: customized?.smile?.trim().isNotEmpty == true
            ? customized!.smile!.trim()
            : 'Smile',
      );
      base.add(smileItem);
      return base;
    }
    base.shuffle();
    return base;
  }
}
