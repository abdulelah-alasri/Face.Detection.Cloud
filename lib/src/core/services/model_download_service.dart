import 'dart:async';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:http/http.dart' as http;

import '../../models/liveness_detection_cloud_config.dart';
import 'model_cache_service.dart';

class DownloadProgress {
  const DownloadProgress({
    required this.fileName,
    required this.receivedBytes,
    required this.totalBytes,
    required this.speedBytesPerSec,
    required this.completedFiles,
    required this.totalFiles,
    this.failed = false,
    this.completed = false,
    this.errorMessage,
  });

  final String fileName;
  final int receivedBytes;
  final int totalBytes;
  final double speedBytesPerSec;
  final int completedFiles;
  final int totalFiles;
  final bool failed;
  final bool completed;
  final String? errorMessage;

  double get ratio =>
      totalBytes <= 0 ? 0 : (receivedBytes / totalBytes).clamp(0, 1);
}

class ModelDownloadService {
  ModelDownloadService({http.Client? client, ModelCacheService? cacheService})
    : _client = client ?? http.Client(),
      _cacheService = cacheService ?? ModelCacheService();

  final http.Client _client;
  final ModelCacheService _cacheService;

  Stream<DownloadProgress> downloadModels(
    LivenessDownloadConfig config,
  ) async* {
    final models = <({LivenessModelSource source, bool isFaceDetector})>[
      (source: config.models.faceDetector, isFaceDetector: true),
      (source: config.models.antiSpoof, isFaceDetector: false),
      (source: config.models.faceNet, isFaceDetector: false),
    ];
    for (int i = 0; i < models.length; i++) {
      final model = models[i].source;
      int retries = 0;
      while (true) {
        try {
          yield* _downloadOne(
            source: model,
            isFaceDetector: models[i].isFaceDetector,
            modelsBaseUrl: config.modelsBaseUrl,
            completedFiles: i,
            totalFiles: models.length,
            connectTimeout: config.connectTimeout,
            receiveTimeout: config.receiveTimeout,
          );
          break;
        } catch (e) {
          if (retries >= config.retryCount) {
            yield DownloadProgress(
              fileName: model.fileName,
              receivedBytes: 0,
              totalBytes: 0,
              speedBytesPerSec: 0,
              completedFiles: i,
              totalFiles: models.length,
              failed: true,
              errorMessage: '$e',
            );
            rethrow;
          }
          retries++;
        }
      }
    }
    await _cacheService.saveMeta({
      'updatedAt': DateTime.now().toIso8601String(),
      'files': models.map((e) => e.source.fileName).toList(),
    });
  }

  Stream<DownloadProgress> _downloadOne({
    required LivenessModelSource source,
    required bool isFaceDetector,
    required String? modelsBaseUrl,
    required int completedFiles,
    required int totalFiles,
    required Duration connectTimeout,
    required Duration receiveTimeout,
  }) async* {
    final resolvedUrl = _resolveModelUrl(
      source: source,
      isFaceDetector: isFaceDetector,
      modelsBaseUrl: modelsBaseUrl,
    );
    if (resolvedUrl.isEmpty) {
      throw const HttpException('Missing model URL');
    }
    final request = http.Request('GET', Uri.parse(resolvedUrl));
    final response = await _client.send(request).timeout(connectTimeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('HTTP ${response.statusCode} for $resolvedUrl');
    }
    final total = response.contentLength ?? 0;
    final path = await _cacheService.getModelPath(source.fileName);
    final file = File(path);
    final sink = file.openWrite();
    int received = 0;
    final start = DateTime.now();

    try {
      await for (final chunk in response.stream.timeout(receiveTimeout)) {
        sink.add(chunk);
        received += chunk.length;
        final elapsedMs = DateTime.now().difference(start).inMilliseconds;
        final speed = elapsedMs <= 0 ? 0.0 : received * 1000 / elapsedMs;
        yield DownloadProgress(
          fileName: source.fileName,
          receivedBytes: received,
          totalBytes: total,
          speedBytesPerSec: speed,
          completedFiles: completedFiles,
          totalFiles: totalFiles,
        );
      }
    } finally {
      await sink.flush();
      await sink.close();
    }

    if (source.fileName.toLowerCase().endsWith('.task')) {
      await _extractTaskArchive(path);
    }
  }

  String _resolveModelUrl({
    required LivenessModelSource source,
    required bool isFaceDetector,
    required String? modelsBaseUrl,
  }) {
    final direct = source.resolvedUrl(isFaceDetector: isFaceDetector);
    if (direct.isNotEmpty) return direct;
    final base = modelsBaseUrl?.trim() ?? '';
    if (base.isNotEmpty) {
      final sanitizedBase = base.endsWith('/')
          ? base.substring(0, base.length - 1)
          : base;
      final file = source.fileName.startsWith('/')
          ? source.fileName.substring(1)
          : source.fileName;
      return '$sanitizedBase/$file';
    }
    return '';
  }

  Future<void> _extractTaskArchive(String taskFilePath) async {
    final input = InputFileStream(taskFilePath);
    final archive = ZipDecoder().decodeStream(input);
    for (final file in archive.files) {
      if (!file.isFile) continue;
      final outPath = '${File(taskFilePath).parent.path}/${file.name}';
      final outFile = File(outPath);
      if (!await outFile.parent.exists()) {
        await outFile.parent.create(recursive: true);
      }
      await outFile.writeAsBytes(file.content as List<int>);
    }
    await input.close();
  }
}
