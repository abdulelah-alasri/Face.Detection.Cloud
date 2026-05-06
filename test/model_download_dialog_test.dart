import 'package:face_detection_cloud/src/core/services/model_download_service.dart';
import 'package:face_detection_cloud/src/presentation/widgets/model_download_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows progress details and retry when failed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ModelDownloadDialog(
            title: 'Preparing',
            retryText: 'Retry',
            progress: const DownloadProgress(
              fileName: 'facenet.tflite',
              receivedBytes: 50,
              totalBytes: 100,
              speedBytesPerSec: 1024,
              completedFiles: 1,
              totalFiles: 3,
              failed: true,
              errorMessage: 'failed',
            ),
            onRetry: () {},
          ),
        ),
      ),
    );

    expect(find.text('Preparing'), findsOneWidget);
    expect(find.text('facenet.tflite'), findsOneWidget);
    expect(find.text('50.0%'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
