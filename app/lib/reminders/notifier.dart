import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../config.dart';
import 'reminders.dart';

/// Shows reminders, also when the app is closed.
abstract class Notifier {
  /// Asks the person if needed. False when notifications are not allowed.
  Future<bool> allow();

  /// Sets exactly these, and removes the ones set before.
  Future<void> replaceAll(List<Reminder> reminders);
}

/// Reminders set on the device itself. Nothing passes through a server.
class DeviceNotifier implements Notifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _start() => _ready ??= _plugin
      .initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_reminder'),
          iOS: _apple,
          macOS: _apple,
          windows: WindowsInitializationSettings(
            appName: appName,
            // Not shown to people. A new id would leave reminders set under the old one.
            appUserModelId: 'Keyani.PersonalCare.App',
            guid: '6b7f8f0e-6c0a-4f0e-9a51-6a2f6f1f2b77',
            groupName: 'reminders',
          ),
        ),
      )
      .then((_) {});

  static const _apple = DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'The reminders you chose in Profile',
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
    windows: WindowsNotificationDetails(),
  );

  @override
  Future<bool> allow() async {
    await _start();
    return switch (defaultTargetPlatform) {
          TargetPlatform.android =>
            await _plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.requestNotificationsPermission(),
          TargetPlatform.iOS =>
            await _plugin
                .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin
                >()
                ?.requestPermissions(alert: true, sound: true),
          TargetPlatform.macOS =>
            await _plugin
                .resolvePlatformSpecificImplementation<
                  MacOSFlutterLocalNotificationsPlugin
                >()
                ?.requestPermissions(alert: true, sound: true),
          _ => true,
        } ??
        false;
  }

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {
    await _start();
    await _plugin.cancelAll();
    for (final (id, r) in reminders.indexed) {
      await _plugin.zonedSchedule(
        id: id,
        title: r.kind.title,
        body: r.kind.body,
        // Each one is a moment, so no time zone data is needed.
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        notificationDetails: _details,
        // A few minutes late is fine, and needs no extra permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
