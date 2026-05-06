import 'package:flutter/material.dart';

import '../../core/services/model_download_service.dart';

class ModelDownloadDialog extends StatelessWidget {
  const ModelDownloadDialog({
    super.key,
    required this.title,
    required this.retryText,
    required this.progress,
    required this.onRetry,
  });

  final String title;
  final String retryText;
  final DownloadProgress progress;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final speedKB = progress.speedBytesPerSec / 1024;
    final speedText = speedKB >= 1024
        ? '${(speedKB / 1024).toStringAsFixed(2)} MB/s'
        : '${speedKB.toStringAsFixed(1)} KB/s';
    return AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (progress.completed)
            Center(
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutBack,
                tween: Tween(begin: 0.5, end: 1),
                builder: (context, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                  size: 72,
                ),
              ),
            )
          else ...[
            Text(progress.fileName),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress.ratio),
            const SizedBox(height: 8),
            Text('${(progress.ratio * 100).toStringAsFixed(1)}%'),
            Text(speedText),
            Text('${progress.completedFiles}/${progress.totalFiles}'),
          ],
          if (progress.failed && progress.errorMessage != null)
            Text(
              progress.errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
        ],
      ),
      actions: [
        if (progress.failed)
          TextButton(onPressed: onRetry, child: Text(retryText)),
      ],
    );
  }
}
