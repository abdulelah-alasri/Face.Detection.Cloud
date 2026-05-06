import 'package:shared_preferences/shared_preferences.dart';

class LivenessCooldownState {
  const LivenessCooldownState({
    required this.isInCooldown,
    required this.remaining,
    required this.failedAttempts,
  });

  final bool isInCooldown;
  final Duration remaining;
  final int failedAttempts;
}

class LivenessCooldownService {
  LivenessCooldownService._();
  static final LivenessCooldownService instance = LivenessCooldownService._();

  static const _kAttempts = 'fdc_failed_attempts';
  static const _kUntil = 'fdc_cooldown_until_ms';
  int _maxFailedAttempts = 3;
  int _cooldownMinutes = 10;

  void configure({
    required int maxFailedAttempts,
    required int cooldownMinutes,
  }) {
    _maxFailedAttempts = maxFailedAttempts;
    _cooldownMinutes = cooldownMinutes;
  }

  Future<LivenessCooldownState> getCooldownState() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    final until = prefs.getInt(_kUntil) ?? 0;
    final attempts = prefs.getInt(_kAttempts) ?? 0;
    if (until > now) {
      return LivenessCooldownState(
        isInCooldown: true,
        remaining: Duration(milliseconds: until - now),
        failedAttempts: attempts,
      );
    }
    return LivenessCooldownState(
      isInCooldown: false,
      remaining: Duration.zero,
      failedAttempts: attempts,
    );
  }

  Future<void> recordSuccessfulAttempt() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAttempts);
    await prefs.remove(_kUntil);
  }

  Future<void> recordFailedAttempt() async {
    final prefs = await SharedPreferences.getInstance();
    final current = (prefs.getInt(_kAttempts) ?? 0) + 1;
    await prefs.setInt(_kAttempts, current);
    if (current >= _maxFailedAttempts) {
      final until = DateTime.now()
          .add(Duration(minutes: _cooldownMinutes))
          .millisecondsSinceEpoch;
      await prefs.setInt(_kUntil, until);
    }
  }
}
