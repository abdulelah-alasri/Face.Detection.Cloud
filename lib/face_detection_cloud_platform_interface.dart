import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'face_detection_cloud_method_channel.dart';

abstract class FaceDetectionCloudPlatform extends PlatformInterface {
  /// Constructs a FaceDetectionCloudPlatform.
  FaceDetectionCloudPlatform() : super(token: _token);

  static final Object _token = Object();

  static FaceDetectionCloudPlatform _instance =
      MethodChannelFaceDetectionCloud();

  /// The default instance of [FaceDetectionCloudPlatform] to use.
  ///
  /// Defaults to [MethodChannelFaceDetectionCloud].
  static FaceDetectionCloudPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FaceDetectionCloudPlatform] when
  /// they register themselves.
  static set instance(FaceDetectionCloudPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
