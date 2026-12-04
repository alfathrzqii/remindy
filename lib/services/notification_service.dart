import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../data/models/task_model.dart';
import '../theme/expressive_tokens.dart';

/// Scheduling contract used by [TaskViewModel] so notification scheduling can
/// be mocked cleanly in tests without touching platform plugins.
abstract interface class TaskNotificationScheduler {
  Future<void> ensureInitialized();
  Future<void> scheduleTaskNotification(TaskModel task);
  Future<void> cancelNotification(int taskId);
  Future<void> cancelAll();
}

class NotificationService implements TaskNotificationScheduler {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const MethodChannel _timezoneChannel = MethodChannel(
    'com.imkadev.remindy/timezone',
  );
  static const String channelId = 'remindy_channel_id';
  static const String channelName = 'Remindy Notifications';
  static const String channelDesc = 'Pengingat tugas akademik';
  static const String _smallIcon = '@drawable/ic_stat_remindy';

  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: _smallIcon,
    ),
  );

  Future<void>? _initFuture;
  bool _initialized = false;

  /// Lazily initializes timezone (10-year slim DB) and notification channel
  /// exactly once, never blocking cold start before `runApp()`.
  @override
  Future<void> ensureInitialized() {
    if (_initialized) return Future<void>.value();
    return _initFuture ??= _initInternal();
  }

  Future<void> _initInternal() async {
    try {
      tz_data.initializeTimeZones();
      try {
        final currentTimeZone = await _timezoneChannel.invokeMethod<String>(
          'getLocalTimezone',
        );
        if (currentTimeZone != null && currentTimeZone.isNotEmpty) {
          tz.setLocalLocation(tz.getLocation(currentTimeZone));
        } else {
          tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
        }
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      }

      const initSettings = InitializationSettings(
        android: AndroidInitializationSettings(_smallIcon),
      );

      await _plugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (details) {
          if (kDebugMode) {
            debugPrint('Notifikasi diklik: ${details.payload}');
          }
        },
      );

      final androidImpl = _androidPlugin;
      if (androidImpl != null) {
        await androidImpl.requestNotificationsPermission();
        await androidImpl.createNotificationChannel(
          const AndroidNotificationChannel(
            channelId,
            channelName,
            description: channelDesc,
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
          ),
        );
      }

      _initialized = true;
    } catch (e) {
      _initFuture = null;
      if (kDebugMode) {
        debugPrint('NotificationService init error: $e');
      }
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _androidPlugin =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// Checks Android 12+ exact alarm permission natively via
  /// `flutter_local_notifications` (no `permission_handler` dependency needed).
  Future<void> checkAndroidScheduleExactAlarmPermission(
    BuildContext context,
  ) async {
    if (kIsWeb || !Platform.isAndroid) return;
    await ensureInitialized();

    final androidImpl = _androidPlugin;
    if (androidImpl == null) return;

    final canSchedule = await androidImpl.canScheduleExactNotifications();
    if (canSchedule != false || !context.mounted) return;

    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 48,
          height: 48,
          decoration: ShapeDecoration(
            color: scheme.primaryContainer,
            shape: MaterialShapeBorder(shape: MaterialShapes.cookie7Sided),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.alarm_on_rounded,
            color: scheme.onPrimaryContainer,
          ),
        ),
        title: const Text('Izinkan Alarm Tepat Waktu'),
        content: Text(
          'Agar pengingat Remindy berbunyi tepat saat deadline, aktifkan izin '
          '"Alarms & Reminders" di pengaturan sistem.',
          style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Nanti Saja'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await androidImpl.requestExactAlarmsPermission();
            },
            child: Text(
              'Buka Pengaturan',
              style: expressiveType.labelLargeEmphasized.copyWith(
                color: scheme.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Future<void> scheduleTaskNotification(TaskModel task) async {
    if (!task.isReminderActive || task.isDone || task.id == null) return;
    await ensureInitialized();
    if (!_initialized) return;

    final notificationId = task.id!;
    final deadline = task.deadline;
    final now = DateTime.now();

    final canExact = await _canScheduleExact();
    final scheduleMode = canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    if (deadline.isAfter(now)) {
      await _scheduleOneShot(
        id: notificationId * 10 + 0,
        title: 'Waktunya Deadline!',
        body: "Tugas '${task.title}' harus selesai sekarang.",
        scheduledDate: deadline,
        scheduleMode: scheduleMode,
      );
    }

    final hMin1 = deadline.subtract(const Duration(hours: 1));
    if (hMin1.isAfter(now)) {
      await _scheduleOneShot(
        id: notificationId * 10 + 1,
        title: '1 Jam Lagi!',
        body: "Yuk selesaikan '${task.title}' segera.",
        scheduledDate: hMin1,
        scheduleMode: scheduleMode,
      );
    }

    final hMin24 = deadline.subtract(const Duration(days: 1));
    if (hMin24.isAfter(now)) {
      await _scheduleOneShot(
        id: notificationId * 10 + 2,
        title: 'Deadline Besok!',
        body: "Persiapkan tugas '${task.title}' dari sekarang.",
        scheduledDate: hMin24,
        scheduleMode: scheduleMode,
      );
    }
  }

  Future<bool> _canScheduleExact() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      return (await _androidPlugin?.canScheduleExactNotifications()) ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _scheduleOneShot({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required AndroidScheduleMode scheduleMode,
  }) async {
    try {
      final scheduledTZ = tz.TZDateTime.from(scheduledDate, tz.local);
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledTZ,
        _notificationDetails,
        androidScheduleMode: scheduleMode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error scheduling notification: $e');
      }
    }
  }

  @override
  Future<void> cancelNotification(int taskId) async {
    if (!_initialized) return;
    await Future.wait<void>(<Future<void>>[
      _plugin.cancel(taskId * 10 + 0),
      _plugin.cancel(taskId * 10 + 1),
      _plugin.cancel(taskId * 10 + 2),
    ]);
  }

  @override
  Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }
}
