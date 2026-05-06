import 'dart:io';

import 'package:face_detection_cloud/src/core/services/model_cache_service.dart';
import 'package:face_detection_cloud/src/core/services/model_download_service.dart';
import 'package:face_detection_cloud/src/models/liveness_detection_cloud_config.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_test/flutter_test.dart';

class _FakeCacheService extends ModelCacheService {
  _FakeCacheService(this.baseDir);

  final Directory baseDir;

  @override
  Future<String> getModelPath(String fileName) async {
    if (!await baseDir.exists()) {
      await baseDir.create(recursive: true);
    }
    return '${baseDir.path}/$fileName';
  }

  @override
  Future<void> saveMeta(Map<String, dynamic> data) async {
    final file = File('${baseDir.path}/meta.json');
    await file.writeAsString(data.toString());
  }
}

void main() {
  group('ModelDownloadService', () {
    late HttpServer server;
    late Directory temp;
    late ModelDownloadService service;

    setUp(() async {
      temp = await Directory.systemTemp.createTemp('fdc_test_');
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        request.response
          ..statusCode = 200
          ..headers.contentType = ContentType.binary
          ..add(List<int>.generate(1024, (i) => i % 255));
        await request.response.close();
      });
      service = ModelDownloadService(
        client: http.Client(),
        cacheService: _FakeCacheService(temp),
      );
    });

    tearDown(() async {
      await server.close(force: true);
      if (await temp.exists()) {
        await temp.delete(recursive: true);
      }
    });

    test('downloads all configured models', () async {
      final base = 'http://${server.address.host}:${server.port}';
      final config = LivenessDownloadConfig(
        models: LivenessModelBundle(
          faceDetector: LivenessModelSource(
            fileName: 'face_detector.tflite',
            url: '$base/face',
          ),
          antiSpoof: LivenessModelSource(
            fileName: 'anti.tflite',
            url: '$base/anti',
          ),
          faceNet: LivenessModelSource(
            fileName: 'facenet.tflite',
            url: '$base/facenet',
          ),
        ),
      );

      await service.downloadModels(config).drain();

      expect(File('${temp.path}/face_detector.tflite').existsSync(), isTrue);
      expect(File('${temp.path}/anti.tflite').existsSync(), isTrue);
      expect(File('${temp.path}/facenet.tflite').existsSync(), isTrue);
    });
  });
}
