# face_detection_cloud

On-demand liveness detection flow for Flutter apps.  
It downloads required TFLite models from cloud URLs on first use, caches them
locally, and then opens the same liveness UX flow (tutorial + oval progress +
step-by-step verification).

## Main API

Use:

- `FaceDetectionCloud().livenessDetection(context: ..., config: ...)`

The API follows the same high-level flow as `face_detection`:

1. Cooldown check.
2. Ensure models are available locally (download if needed).
3. Show tutorial.
4. Run liveness flow.
5. Record success/failure for cooldown logic.

## Example Config

```dart
final result = await FaceDetectionCloud().livenessDetection(
  context: context,
  config: LivenessDetectionCloudConfig(
    cameraResolution: ResolutionPreset.high,
    downloadConfig: LivenessDownloadConfig(
      // Optional: one base URL for all model files
      modelsBaseUrl: 'https://your-cdn/models',
      // models is optional. Defaults:
      // face_landmarker.task, FaceAntiSpoofing_new.tflite, facenet.tflite
    ),
  ),
);
```

## Download and Cache Behavior

- Models are downloaded only when missing in local cache.
- You can use either:
  - one shared base URL via `downloadConfig.modelsBaseUrl`, or
  - separate per-model URLs (`faceDetector.url`, `antiSpoof.url`, `faceNet.url`).
- `models` is optional and defaults to:
  - `face_landmarker.task`
  - `FaceAntiSpoofing_new.tflite`
  - `facenet.tflite`
- If `faceDetector.url` is empty, a default URL is used automatically:
  - `https://storage.googleapis.com/mediapipe-models/face_landmarker/face_landmarker/float16/latest/face_landmarker.task`
- `face_landmarker.task` is extracted automatically after download, and
  `face_landmarks_detector.tflite` is loaded internally for inference.
- Progress dialog shows:
  - current file
  - percentage
  - speed (KB/s or MB/s)
  - completed files count
- If download fails, user can retry from the same dialog.
- Cache directory is created under app documents directory.

## Required Models

At minimum, provide:

1. Face landmarker task file (`face_landmarker.task`)
2. Anti-spoof model (`FaceAntiSpoofing_new.tflite`)
3. Embedding model (`facenet.tflite`)

## Recommended Model Sources

Use stable and trusted sources only. Good starting points:

- TensorFlow Lite model zoo: [https://www.tensorflow.org/lite/models](https://www.tensorflow.org/lite/models)
- MediaPipe models and tasks: [https://ai.google.dev/edge/mediapipe/solutions/vision](https://ai.google.dev/edge/mediapipe/solutions/vision)
- Community anti-spoof implementations (evaluate carefully): [https://github.com/topics/face-anti-spoofing](https://github.com/topics/face-anti-spoofing)

Always validate model licenses, privacy requirements, and production accuracy
before release.

