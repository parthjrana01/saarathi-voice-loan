import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Thin wrapper over flutter_local_notifications. Every notification carries
/// the application id as payload; tapping one calls [onOpen].
class NotificationService {
  static const nudgeId = 1001;
  static const _updates = 'application_updates';
  static const _reminders = 'reminders';
  static const _icon = 'ic_stat_saarathi';

  /// Brand saffron: tints the status icon and app name.
  static const _accent = Color(0xFFE8892B);

  final _plugin = FlutterLocalNotificationsPlugin();
  void Function(String appId)? onOpen;
  String? _launchAppId;

  /// Channels are named in the UI language at first launch.
  Future<void> init({required String updatesName, required String remindersName}) async {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on Exception {
      tz.setLocalLocation(tz.UTC);
    }
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings(_icon)),
      onDidReceiveNotificationResponse: (r) {
        final appId = r.payload;
        if (appId != null && appId.isNotEmpty) onOpen?.call(appId);
      },
    );
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(
      AndroidNotificationChannel(_updates, updatesName, importance: Importance.high),
    );
    await android?.createNotificationChannel(AndroidNotificationChannel(_reminders, remindersName));
    await android?.requestNotificationsPermission();
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) _launchAppId = launch!.notificationResponse?.payload;
  }

  /// The application a notification tap launched the app for, once.
  String? takeLaunchAppId() {
    final id = _launchAppId;
    _launchAppId = null;
    return id;
  }

  /// [subText] (the application number) shows next to the app name; the
  /// body expands to full length.
  Future<void> showStatus({
    required String appId,
    required String title,
    required String body,
    required String subText,
    required String channelName,
  }) => _plugin.show(
    id: appId.codeUnits.fold<int>(0, (h, c) => (h * 31 + c) & 0x3fffffff),
    title: title,
    body: body,
    payload: appId,
    notificationDetails: _details(
      channel: _updates,
      channelName: channelName,
      title: title,
      body: body,
      subText: subText,
      importance: Importance.high,
      category: AndroidNotificationCategory.status,
    ),
  );

  /// One nudge at a time: scheduling again replaces it (same id).
  Future<void> scheduleNudge({
    required String appId,
    required String title,
    required String body,
    required String subText,
    required String channelName,
    required Duration after,
  }) => _plugin.zonedSchedule(
    id: nudgeId,
    scheduledDate: tz.TZDateTime.now(tz.local).add(after),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    title: title,
    body: body,
    payload: appId,
    notificationDetails: _details(
      channel: _reminders,
      channelName: channelName,
      title: title,
      body: body,
      subText: subText,
      importance: Importance.defaultImportance,
      category: AndroidNotificationCategory.reminder,
    ),
  );

  NotificationDetails _details({
    required String channel,
    required String channelName,
    required String title,
    required String body,
    required String subText,
    required Importance importance,
    required AndroidNotificationCategory category,
  }) => NotificationDetails(
    android: AndroidNotificationDetails(
      channel,
      channelName,
      importance: importance,
      priority: importance == Importance.high ? Priority.high : Priority.defaultPriority,
      icon: _icon,
      color: _accent,
      subText: subText,
      category: category,
      ticker: title,
      styleInformation: BigTextStyleInformation(body, contentTitle: title, summaryText: subText),
    ),
  );

  Future<void> cancelNudge() => _plugin.cancel(id: nudgeId);
}
