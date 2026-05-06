import 'package:flutter/material.dart';
import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:face_detection_cloud/face_detection_cloud.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _platformVersion = 'Unknown';
  String _livenessResult = '-';
  final _faceDetectionCloudPlugin = FaceDetectionCloud();

  @override
  void initState() {
    super.initState();
    initPlatformState();
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initPlatformState() async {
    String platformVersion;
    // Platform messages may fail, so we use a try/catch PlatformException.
    // We also handle the message potentially returning null.
    try {
      platformVersion =
          await _faceDetectionCloudPlugin.getPlatformVersion() ??
          'Unknown platform version';
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) return;

    setState(() {
      _platformVersion = platformVersion;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Plugin example app')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Running on: $_platformVersion\n'),
              const SizedBox(height: 12),
              Text('Liveness result: $_livenessResult'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final result = await _faceDetectionCloudPlugin.livenessDetection(
                    context: context,
                    config: LivenessDetectionCloudConfig(
                      cameraResolution: ResolutionPreset.high,
                      useCustomizedLabel: true,
                      customizedLabel: LivenessDetectionLabelModel(
                        blink: 'Blink 2-3 Times',
                        lookUp: 'Look UP',
                        lookDown: 'Look DOWN',
                        lookLeft: 'Look LEFT',
                        lookRight: 'Look RIGHT',
                        smile: 'Smile',
                      ),
                      useCustomizedTutorialLabel: true,
                      customizedTutorialLabel: LivenessDetectionTutorialLabelModel(
                        title: 'Liveness Detection Tutorial',
                        startButton: 'Start the Liveness Detection System',
                        instructions: const [
                          LivenessDetectionTutorialInstruction(
                            title: 'Sufficient Lighting',
                            description:
                                'Make sure your face is clearly visible with good light.',
                          ),
                          LivenessDetectionTutorialInstruction(
                            title: 'Center Face in Oval',
                            description:
                                'Keep your face centered and complete each requested step.',
                          ),
                        ],
                      ),
                      downloadConfig: LivenessDownloadConfig(
                        // Flexible mode: set one base URL for all model files.
                        modelsBaseUrl: 'https://example.com/models',
                        // models is optional now. If omitted, default names are:
                        // face_landmarker.task, FaceAntiSpoofing_new.tflite, facenet.tflite
                        // You can still override any model when needed:
                        // models: LivenessModelBundle(
                        //   faceDetector: LivenessModelSource(fileName: 'face_landmarker.task'),
                        //   antiSpoof: LivenessModelSource(fileName: 'FaceAntiSpoofing_new.tflite'),
                        //   faceNet: LivenessModelSource(fileName: 'facenet.tflite'),
                        // ),
                      ),
                    ),
                  );
                  if (!mounted) return;
                  setState(() {
                    _livenessResult = result ?? 'cancelled';
                  });
                },
                child: const Text('Start liveness'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
