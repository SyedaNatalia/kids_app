import 'dart:async';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ScreenTimeService
/// Manages daily screen time limits, countdown timer, warnings, and
/// automatically disables WiFi when time limit is reached.
class ScreenTimeService {
  static final ScreenTimeService _instance = ScreenTimeService._internal();
  factory ScreenTimeService() => _instance;
  ScreenTimeService._internal();

  Timer? _countdownTimer;
  int _remainingSeconds = 0;
  final StreamController<int> _timerStream = StreamController<int>.broadcast();

  Stream<int> get timerStream => _timerStream.stream; // seconds remaining

  final FlutterLocalNotificationsPlugin _notif = FlutterLocalNotificationsPlugin();

  // ── Initialize ─────────────────────────────────────────────────────────
  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    await _notif.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );
    _initForegroundTask();
  }

  void _initForegroundTask() {
    FlutterForegroundTask.initCommunicationPort();
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'kidguard_timer',
        channelName: 'KidGuard Screen Timer',
        channelDescription: 'Tracks your child\'s screen time',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(showNotification: true),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(1000),
        autoRunOnBoot: true,
        allowWifiLock: true,
      ),
    );
  }

  // ── Start Timer ────────────────────────────────────────────────────────
  Future<void> startTimer({
    required String childId,
    required int limitMinutes,
    required bool disableWifiOnTimeout,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final usedToday = prefs.getInt('used_today_$childId') ?? 0;
    final remaining = (limitMinutes * 60) - usedToday;

    if (remaining <= 0) {
      await _onTimeUp(childId, disableWifiOnTimeout);
      return;
    }

    _remainingSeconds = remaining;
    _countdownTimer?.cancel();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      _remainingSeconds--;
      _timerStream.add(_remainingSeconds);

      // Save progress
      final used = (limitMinutes * 60) - _remainingSeconds;
      await prefs.setInt('used_today_$childId', used);

      // ── Warning notifications ──────────────────────────────────────
      if (_remainingSeconds == 300) { // 5 min warning
        await _showNotification(
          '⏰ 5 Minutes Left!',
          'Screen time ending soon. Finish up!',
        );
      }
      if (_remainingSeconds == 60) { // 1 min warning
        await _showNotification(
          '⚠️ 1 Minute Left!',
          'Screen time almost over!',
        );
      }

      // ── Time Up ────────────────────────────────────────────────────
      if (_remainingSeconds <= 0) {
        timer.cancel();
        await _onTimeUp(childId, disableWifiOnTimeout);
      }
    });
  }

  // ── Time's Up Handler ──────────────────────────────────────────────────
  Future<void> _onTimeUp(String childId, bool disableWifi) async {
    _timerStream.add(0);

    await _showNotification(
      '🔴 Screen Time Over!',
      'Your child\'s screen time has ended for today.',
    );

    // ── Disable WiFi (Android only) ────────────────────────────────
    if (disableWifi) {
      try {
        await WiFiForIoTPlugin.setEnabled(false);
        await _showNotification(
          '📶 WiFi Disabled',
          'WiFi turned off as screen time limit reached.',
        );
      } catch (e) {
        // WiFi control may need root on some devices — handle gracefully
      }
    }

    // ── Schedule background check via WorkManager ──────────────────
    await Workmanager().registerOneOffTask(
      'timeout_$childId',
      'screenTimeTimeout',
      inputData: {'childId': childId, 'disableWifi': disableWifi},
    );
  }

  // ── Award Bonus Time (parent reward) ──────────────────────────────────
  Future<void> addBonusTime(String childId, int bonusMinutes) async {
    _remainingSeconds += bonusMinutes * 60;
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt('used_today_$childId') ?? 0;
    await prefs.setInt('used_today_$childId', current - (bonusMinutes * 60));
  }

  // ── Bedtime Check ──────────────────────────────────────────────────────
  bool isBedtime(String bedtimeStart, String bedtimeEnd) {
    final now = DateTime.now();
    final startParts = bedtimeStart.split(':');
    final endParts   = bedtimeEnd.split(':');
    final start = DateTime(now.year, now.month, now.day,
        int.parse(startParts[0]), int.parse(startParts[1]));
    final end   = DateTime(now.year, now.month, now.day,
        int.parse(endParts[0]),   int.parse(endParts[1]));

    if (start.isBefore(end)) return now.isAfter(start) && now.isBefore(end);
    // Handles overnight (e.g., 21:00 → 07:00)
    return now.isAfter(start) || now.isBefore(end);
  }

  // ── Reset daily usage (called at midnight via WorkManager) ────────────
  Future<void> resetDailyUsage(String childId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('used_today_$childId', 0);
  }

  // ── Get remaining time as formatted string ─────────────────────────────
  String get formattedRemaining {
    final hours   = _remainingSeconds ~/ 3600;
    final minutes = (_remainingSeconds % 3600) ~/ 60;
    final secs    = _remainingSeconds % 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m ${secs.toString().padLeft(2, '0')}s';
  }

  Future<void> _showNotification(String title, String body) async {
    await _notif.show(
      DateTime.now().millisecond,
      title, body,
      const NotificationDetails(
        android: AndroidNotificationDetails('kidguard', 'KidGuard',
            importance: Importance.high, priority: Priority.high),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  void dispose() {
    _countdownTimer?.cancel();
    _timerStream.close();
  }
}