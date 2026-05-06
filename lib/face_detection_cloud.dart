import 'dart:async';

import 'package:flutter/material.dart';

import 'face_detection_cloud_platform_interface.dart';
import 'src/core/services/liveness_cooldown_service.dart';
import 'src/core/services/liveness_inference_service.dart';
import 'src/core/services/liveness_localization.dart';
import 'src/core/services/model_cache_service.dart';
import 'src/core/services/model_download_service.dart';
import 'src/models/liveness_detection_cloud_config.dart';
import 'src/models/liveness_detection_threshold.dart';
import 'src/presentation/views/liveness_detection_tutorial_view.dart';
import 'src/presentation/views/liveness_detection_view.dart';
import 'src/presentation/widgets/liveness_cooldown_widget.dart';
import 'src/presentation/widgets/model_download_dialog.dart';

export 'src/models/liveness_detection_cloud_config.dart';
export 'src/models/liveness_detection_threshold.dart';
export 'src/models/liveness_detection_label_model.dart';
export 'src/models/liveness_detection_tutorial_label_model.dart';

class FaceDetectionCloud {
  FaceDetectionCloud._privateConstructor();
  static final FaceDetectionCloud instance =
      FaceDetectionCloud._privateConstructor();
  factory FaceDetectionCloud() => instance;

  final List<LivenessDetectionThreshold> _thresholds = [];
  List<LivenessDetectionThreshold> get thresholdConfig => _thresholds;

  Future<String?> getPlatformVersion() {
    return FaceDetectionCloudPlatform.instance.getPlatformVersion();
  }

  final ModelCacheService _cacheService = ModelCacheService();
  final ModelDownloadService _downloadService = ModelDownloadService();
  final LivenessInferenceService _inferenceService = LivenessInferenceService();

  Future<String?> livenessDetection({
    required BuildContext context,
    required LivenessDetectionCloudConfig config,
  }) async {
    final localization = await LivenessLocalization.load(config.language);

    if (config.enableCooldownOnFailure) {
      LivenessCooldownService.instance.configure(
        maxFailedAttempts: config.maxFailedAttempts,
        cooldownMinutes: config.cooldownMinutes,
      );
      final cooldownState = await LivenessCooldownService.instance
          .getCooldownState();
      if (cooldownState.isInCooldown && context.mounted) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => LivenessCooldownWidget(
              cooldownState: cooldownState,
              isDarkMode: config.isDarkMode,
              titleText: localization.t('cooldown.title'),
              descriptionText: localization.t(
                'cooldown.description',
                params: {'attempts': config.maxFailedAttempts},
              ),
              remainingWaitTimeText: localization.t(
                'cooldown.remainingWaitTime',
              ),
              backText: localization.t('common.back'),
            ),
          ),
        );
        return null;
      }
    }

    if (!context.mounted) return null;

    final downloaded = await _ensureModelsDownloaded(
      context: context,
      config: config,
      localization: localization,
    );
    if (!downloaded || !context.mounted) {
      if (config.enableCooldownOnFailure) {
        await LivenessCooldownService.instance.recordFailedAttempt();
      }
      return null;
    }

    await _initInference(config);
    if (!context.mounted) return null;

    final String? capturedFacePath = await (config.startWithInfoScreen
        ? _showTutorialThenDetection(
            context: context,
            config: config,
            localization: localization,
          )
        : Navigator.of(context).push<String?>(
            MaterialPageRoute(
              builder: (_) => LivenessDetectionView(
                config: config,
                inferenceService: _inferenceService,
              ),
            ),
          ));

    if (config.enableCooldownOnFailure) {
      if (capturedFacePath != null) {
        await LivenessCooldownService.instance.recordSuccessfulAttempt();
      } else {
        await LivenessCooldownService.instance.recordFailedAttempt();
      }
    }
    return capturedFacePath;
  }

  Future<void> _initInference(LivenessDetectionCloudConfig config) async {
    final m = config.downloadConfig.models;
    String faceDetectorPath = await _cacheService.getModelPath(
      m.faceDetector.fileName,
    );
    if (m.faceDetector.fileName.toLowerCase().endsWith('.task')) {
      final extracted = await _cacheService
          .getFaceLandmarkerExtractedModelPath();
      faceDetectorPath = extracted;
    }
    final antiSpoofPath = await _cacheService.getModelPath(
      m.antiSpoof.fileName,
    );
    final faceNetPath = await _cacheService.getModelPath(m.faceNet.fileName);
    await _inferenceService.init(
      faceDetectorPath: faceDetectorPath,
      antiSpoofPath: antiSpoofPath,
      faceNetPath: faceNetPath,
    );
    _inferenceService.configureThresholds(thresholdConfig);
  }

  Future<bool> _ensureModelsDownloaded({
    required BuildContext context,
    required LivenessDetectionCloudConfig config,
    required LivenessLocalization localization,
  }) async {
    if (await _cacheService.areAllModelsCached(config.downloadConfig.models)) {
      return true;
    }

    DownloadProgress progress = DownloadProgress(
      fileName: '',
      receivedBytes: 0,
      totalBytes: 0,
      speedBytesPerSec: 0,
      completedFiles: 0,
      totalFiles: config.downloadConfig.models.all.length,
    );
    final progressNotifier = ValueNotifier<DownloadProgress>(progress);
    final doneCompleter = Completer<bool>();

    Future<void> runDownload() async {
      progress = DownloadProgress(
        fileName: progress.fileName,
        receivedBytes: 0,
        totalBytes: 0,
        speedBytesPerSec: 0,
        completedFiles: 0,
        totalFiles: config.downloadConfig.models.all.length,
      );
      progressNotifier.value = progress;
      try {
        await for (final p in _downloadService.downloadModels(
          config.downloadConfig,
        )) {
          progress = p;
          progressNotifier.value = p;
        }
        progress = DownloadProgress(
          fileName: progress.fileName,
          receivedBytes: progress.totalBytes > 0
              ? progress.totalBytes
              : progress.receivedBytes,
          totalBytes: progress.totalBytes > 0
              ? progress.totalBytes
              : progress.receivedBytes,
          speedBytesPerSec: progress.speedBytesPerSec,
          completedFiles: progress.totalFiles,
          totalFiles: progress.totalFiles,
          completed: true,
        );
        progressNotifier.value = progress;
        await Future.delayed(const Duration(milliseconds: 1100));
        if (!doneCompleter.isCompleted) doneCompleter.complete(true);
      } catch (_) {
        progress = DownloadProgress(
          fileName: progress.fileName,
          receivedBytes: progress.receivedBytes,
          totalBytes: progress.totalBytes,
          speedBytesPerSec: progress.speedBytesPerSec,
          completedFiles: progress.completedFiles,
          totalFiles: progress.totalFiles,
          failed: true,
          errorMessage: localization.t('download.failed'),
        );
        progressNotifier.value = progress;
      }
    }

    unawaited(runDownload());

    if (context.mounted) {
      // ignore: use_build_context_synchronously
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return ValueListenableBuilder<DownloadProgress>(
            valueListenable: progressNotifier,
            builder: (buildContext, value, child) {
              if (!value.failed && doneCompleter.isCompleted) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                });
              }
              return ModelDownloadDialog(
                title: localization.t('download.title'),
                retryText: localization.t('common.retry'),
                progress: value,
                onRetry: () => unawaited(runDownload()),
              );
            },
          );
        },
      );
    }

    final ok = await doneCompleter.future.timeout(
      const Duration(minutes: 10),
      onTimeout: () => false,
    );
    progressNotifier.dispose();
    return ok;
  }

  Future<String?> _showTutorialThenDetection({
    required BuildContext context,
    required LivenessDetectionCloudConfig config,
    required LivenessLocalization localization,
  }) async {
    final start = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (tutorialContext) => LivenessDetectionTutorialView(
          title:
              config.shouldUseCustomizedTutorialLabel &&
                  (config.customizedTutorialLabel?.title?.trim().isNotEmpty ??
                      false)
              ? config.customizedTutorialLabel!.title!.trim()
              : localization.t('tutorial.title'),
          startButtonText:
              config.shouldUseCustomizedTutorialLabel &&
                  (config.customizedTutorialLabel?.startButton
                          ?.trim()
                          .isNotEmpty ??
                      false)
              ? config.customizedTutorialLabel!.startButton!.trim()
              : localization.t('tutorial.startButton'),
          isDarkMode: config.isDarkMode,
          instructions: [
            ..._resolvedTutorialInstructions(config, localization),
          ],
          onStartTap: () => Navigator.of(tutorialContext).pop(true),
        ),
      ),
    );

    if (start != true || !context.mounted) {
      return null;
    }
    return Navigator.of(context).push<String?>(
      MaterialPageRoute(
        builder: (_) => LivenessDetectionView(
          config: config,
          inferenceService: _inferenceService,
        ),
      ),
    );
  }

  List<({String title, String description})> _resolvedTutorialInstructions(
    LivenessDetectionCloudConfig config,
    LivenessLocalization localization,
  ) {
    if (config.shouldUseCustomizedTutorialLabel &&
        config.customizedTutorialLabel != null &&
        config.customizedTutorialLabel!.instructions.isNotEmpty) {
      return config.customizedTutorialLabel!.instructions
          .map((e) => (title: e.title ?? '', description: e.description ?? ''))
          .toList();
    }
    return [
      (
        title: localization.t('tutorial.step1.title'),
        description: localization.t('tutorial.step1.desc'),
      ),
      (
        title: localization.t('tutorial.step2.title'),
        description: localization.t('tutorial.step2.desc'),
      ),
      (
        title: localization.t('tutorial.step3.title'),
        description: localization.t(
          'tutorial.step3.desc',
          params: {'seconds': config.durationLivenessVerify ?? 45},
        ),
      ),
    ];
  }
}
