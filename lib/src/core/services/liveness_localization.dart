import '../../models/liveness_detection_cloud_config.dart';

class LivenessLocalization {
  const LivenessLocalization._(this.language);

  final Language language;

  static Future<LivenessLocalization> load(Language language) async {
    return LivenessLocalization._(language);
  }

  String t(String key, {Map<String, Object>? params}) {
    final map = language == Language.ar ? _ar : _en;
    String value = map[key] ?? key;
    params?.forEach((k, v) {
      value = value.replaceAll('{$k}', '$v');
    });
    return value;
  }

  static const Map<String, String> _en = {
    'common.back': 'Back',
    'common.retry': 'Retry download',
    'cooldown.title': 'Try again later',
    'cooldown.description':
        'You reached {attempts} failed attempts. Please wait.',
    'cooldown.remainingWaitTime': 'Remaining wait time',
    'tutorial.title': 'Liveness Detection Tutorial',
    'tutorial.step1.title': 'Sufficient Lighting',
    'tutorial.step1.desc':
        'Ensure good lighting and keep your full face visible.',
    'tutorial.step2.title': 'Face Centering',
    'tutorial.step2.desc': 'Align your face inside the oval frame.',
    'tutorial.step3.title': 'Time Limit Verification',
    'tutorial.step3.desc': 'Complete verification within {seconds} seconds.',
    'tutorial.startButton': 'Start Liveness Detection',
    'status.faceFound': 'Face detected',
    'status.faceNotFound': 'Face not detected',
    'status.multipleFaces': 'Multiple faces detected',
    'status.faceTooFar': 'Move closer to the camera',
    'status.faceOutsideOval': 'Place your face inside the oval',
    'download.title': 'Preparing liveness models',
    'download.downloading': 'Downloading {fileName}',
    'download.completed': 'Download completed',
    'download.failed': 'Download failed',
  };

  static const Map<String, String> _ar = {
    'common.back': 'رجوع',
    'common.retry': 'إعادة التنزيل',
    'cooldown.title': 'حاول لاحقًا',
    'cooldown.description': 'وصلت إلى {attempts} محاولات فاشلة. يرجى الانتظار.',
    'cooldown.remainingWaitTime': 'الوقت المتبقي',
    'tutorial.title': 'تعليمات فحص الحيوية',
    'tutorial.step1.title': 'إضاءة مناسبة',
    'tutorial.step1.desc': 'تأكد من إضاءة جيدة وأن الوجه ظاهر بالكامل.',
    'tutorial.step2.title': 'توسيط الوجه',
    'tutorial.step2.desc': 'ضع وجهك داخل الإطار البيضاوي.',
    'tutorial.step3.title': 'حد زمني للتحقق',
    'tutorial.step3.desc': 'أكمل التحقق خلال {seconds} ثانية.',
    'tutorial.startButton': 'ابدأ فحص الحيوية',
    'status.faceFound': 'تم اكتشاف الوجه',
    'status.faceNotFound': 'لم يتم اكتشاف الوجه',
    'status.multipleFaces': 'تم اكتشاف أكثر من وجه',
    'status.faceTooFar': 'اقترب أكثر من الكاميرا',
    'status.faceOutsideOval': 'ضع وجهك داخل الإطار البيضاوي',
    'download.title': 'تجهيز نماذج الفحص',
    'download.downloading': 'جاري تنزيل {fileName}',
    'download.completed': 'اكتمل التنزيل',
    'download.failed': 'فشل التنزيل',
  };
}
