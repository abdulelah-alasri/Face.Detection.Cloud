import 'package:flutter_test/flutter_test.dart';
import 'package:face_detection_cloud/face_detection_cloud.dart';
import 'package:face_detection_cloud/face_detection_cloud_platform_interface.dart';
import 'package:face_detection_cloud/face_detection_cloud_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFaceDetectionCloudPlatform
    with MockPlatformInterfaceMixin
    implements FaceDetectionCloudPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final FaceDetectionCloudPlatform initialPlatform =
      FaceDetectionCloudPlatform.instance;

  test('$MethodChannelFaceDetectionCloud is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFaceDetectionCloud>());
  });

  test('getPlatformVersion', () async {
    FaceDetectionCloud faceDetectionCloudPlugin = FaceDetectionCloud();
    MockFaceDetectionCloudPlatform fakePlatform =
        MockFaceDetectionCloudPlatform();
    FaceDetectionCloudPlatform.instance = fakePlatform;

    expect(await faceDetectionCloudPlugin.getPlatformVersion(), '42');
  });
}
