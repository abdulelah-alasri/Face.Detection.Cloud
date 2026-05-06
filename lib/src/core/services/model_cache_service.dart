import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../models/liveness_detection_cloud_config.dart';

class ModelCacheService {
  static const _metaFileName = 'models_meta.json';

  Future<Directory> _cacheDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/face_detection_cloud/models');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String> getModelPath(String fileName) async {
    final dir = await _cacheDir();
    return '${dir.path}/$fileName';
  }

  Future<String> getFaceLandmarkerExtractedModelPath() async {
    final dir = await _cacheDir();
    return '${dir.path}/face_landmarks_detector.tflite';
  }

  Future<bool> areAllModelsCached(LivenessModelBundle models) async {
    for (final model in models.all) {
      final path = await getModelPath(model.fileName);
      if (!await File(path).exists()) {
        return false;
      }
    }
    return true;
  }

  Future<void> saveMeta(Map<String, dynamic> data) async {
    final dir = await _cacheDir();
    final file = File('${dir.path}/$_metaFileName');
    await file.writeAsString(jsonEncode(data));
  }
}
