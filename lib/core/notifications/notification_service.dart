import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings();

    const settings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
    );

    await _plugin.initialize(settings);

    final android = AndroidNotificationDetails(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      channelDescription: 'Çalışma ve mola tamamlandığında hatırlatma',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );
    const darwin = DarwinNotificationDetails(
      presentSound: true,
    );

    _androidTemplate = NotificationDetails(
      android: android,
      iOS: darwin,
      macOS: darwin,
    );

    await _ensureAndroidChannel();

    _initialized = true;
  }

  NotificationDetails? _androidTemplate;

  Future<void> _ensureAndroidChannel() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.createNotificationChannel(
        const AndroidNotificationChannel(
          AppConstants.notificationChannelId,
          AppConstants.notificationChannelName,
          description: 'Pomodoro zamanlayıcı bildirimleri',
          importance: Importance.high,
        ),
      );
    }
  }

  Future<bool?> requestPermissionIfNeeded() async {
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return ios.requestPermissions(alert: true, sound: true, badge: true);
    }
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return android.requestNotificationsPermission();
    }
    return true;
  }

  Future<void> showWorkComplete() async {
    if (!_initialized || _androidTemplate == null) return;
    try {
      await _plugin.show(
        AppConstants.notificationWorkId,
        'Çalışma tamamlandı',
        'Kısa bir mola verme zamanı.',
        _androidTemplate!,
      );
    } catch (e, st) {
      debugPrint('Notification error: $e $st');
    }
  }

  Future<void> showBreakComplete() async {
    if (!_initialized || _androidTemplate == null) return;
    try {
      await _plugin.show(
        AppConstants.notificationBreakId,
        'Mola bitti',
        'Odaklanmaya devam edebilirsin.',
        _androidTemplate!,
      );
    } catch (e, st) {
      debugPrint('Notification error: $e $st');
    }
  }
}
