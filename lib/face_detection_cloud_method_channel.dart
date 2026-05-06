import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'face_detection_cloud_platform_interface.dart';

/// An implementation of [FaceDetectionCloudPlatform] that uses method channels.
class MethodChannelFaceDetectionCloud extends FaceDetectionCloudPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('face_detection_cloud');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
