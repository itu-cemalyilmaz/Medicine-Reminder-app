import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:medicine_reminder/l10n/app_localizations.dart';
import 'package:medicine_reminder/features/localization/locale_controller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../models/models.dart';
import '../../services/db.dart';

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  WidgetsFlutterBinding.ensureInitialized();
  NotificationService().handleNotificationResponse(response);
}

class NotificationService {
  NotificationService._();

  static final NotificationService _instance = NotificationService._();

  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _channelId = 'medicine_reminders';
  static const _channelName = 'Medicine Reminders';
  static const _channelDescription =
      'Reminder notifications for your medicines.';
  static const _categoryId = 'medicine_actions';
  static const _actionTaken = 'action_taken';
  static const _actionSnooze = 'action_snooze';
  static const _actionSkip = 'action_skip';

  bool _initialized = false;

  static Future<void> ensureTimezoneInit() async {
    tz.initializeTimeZones();
    final tzInfo = await FlutterTimezone.getLocalTimezone();
    final name = tzInfo.identifier;
    try {
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
  }

  Future<void> init() async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    final darwinInit = DarwinInitializationSettings(
      notificationCategories: [
        DarwinNotificationCategory(
          _categoryId,
          actions: [
            DarwinNotificationAction.plain(
              _actionTaken,
              'Taken / Ald\u0131m',
              options: {DarwinNotificationActionOption.foreground},
            ),
            DarwinNotificationAction.plain(
              _actionSnooze,
              'Snooze / Ertele',
              options: {DarwinNotificationActionOption.foreground},
            ),
            DarwinNotificationAction.plain(
              _actionSkip,
              'Skip / Atla',
              options: {DarwinNotificationActionOption.destructive},
            ),
          ],
        ),
      ],
    );

    final settings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: handleNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    await _createNotificationChannel();
    _initialized = true;
  }

  Future<void> _createNotificationChannel() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;
    await android.createNotificationChannel(const AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDescription,
      importance: Importance.max,
    ));
  }

  Future<bool> requestPermission() async {
    final status = await Permission.notification.status;
    if (status.isGranted) {
      await _requestDarwinPermissionsIfNeeded();
      return true;
    }
    final result = await Permission.notification.request();
    final granted = result.isGranted;
    if (granted) {
      await _requestDarwinPermissionsIfNeeded();
    }
    return granted;
  }

  Future<void> rescheduleAllFromDatabase() async {
    if (!_initialized) {
      await init();
    }
    await _plugin.cancelAll();
    final db = AppDatabase();
    final medicines = await db.getMedicines();
    final now = tz.TZDateTime.now(tz.local);
    final limit = DateTime.now().add(const Duration(days: 30));
    final loc = _currentLocalization();

    var notificationId = 0;
    for (final medicine in medicines) {
      final schedules = await db.getSchedulesFor(medicine.id!);
      for (final schedule in schedules) {
        final times = _parseTimes(schedule.timeOfDay);
        final selectedWeekdays = _selectedWeekdays(schedule.daysMask);
        var day = DateTime(
          medicine.startDate.year,
          medicine.startDate.month,
          medicine.startDate.day,
        );
        final lastDay =
            medicine.endDate.isBefore(limit) ? medicine.endDate : limit;

        while (!day.isAfter(lastDay)) {
          if (selectedWeekdays.contains(day.weekday)) {
            for (final time in times) {
              final scheduledAt = tz.TZDateTime(
                tz.local,
                day.year,
                day.month,
                day.day,
                time.hour,
                time.minute,
              );
              if (scheduledAt.isBefore(now)) {
                await db.ensurePendingLog(
                  medicine.id!,
                  scheduledAt.toLocal(),
                );
                continue;
              }

              final payload = jsonEncode({
                'medicineId': medicine.id,
                'scheduledAt': scheduledAt.toLocal().toIso8601String(),
              });

              // Android 14+ exact alarm iznini zorunlu kılmış.
              // Önce exact deneriz, izin yoksa inexact'e düşmek için catch'leri
              // hata vermeden atlarız.
              try {
                await _plugin.zonedSchedule(
                  notificationId++,
                  medicine.name,
                  medicine.dose,
                  scheduledAt,
                  _notificationDetails(loc),
                  payload: payload,
                  androidScheduleMode:
                      AndroidScheduleMode.inexact, // exact izni gerektirmez
                  uiLocalNotificationDateInterpretation:
                      UILocalNotificationDateInterpretation.absoluteTime,
                  matchDateTimeComponents: null,
                );
              } catch (e) {
                // Bildirim planlanamadıysa sessizce atla
                // (izin reddedilmiş olabilir)
              }
            }
          }
          day = day.add(const Duration(days: 1));
        }
      }
    }
  }

  Future<void> handleNotificationResponse(NotificationResponse response) async {
    final payload = response.payload;
    if (payload == null) return;
    final decoded = jsonDecode(payload) as Map<String, dynamic>;
    final medicineId = decoded['medicineId'] as int;
    final scheduledAt =
        DateTime.parse(decoded['scheduledAt'] as String).toLocal();
    final actionId = response.actionId;
    switch (actionId) {
      case _actionTaken:
        await _markStatus(medicineId, scheduledAt, 'taken');
        break;
      case _actionSnooze:
        await _markStatus(medicineId, scheduledAt, 'snoozed');
        await _scheduleSnoozedReminder(medicineId);
        break;
      case _actionSkip:
        await _markStatus(medicineId, scheduledAt, 'missed');
        break;
      default:
        break;
    }
  }

  Future<void> _markStatus(
    int medicineId,
    DateTime scheduledAt,
    String status,
  ) async {
    final takenAt = status == 'taken' ? DateTime.now() : null;
    await AppDatabase().updateLogStatus(
      medicineId,
      scheduledAt,
      status,
      takenAt: takenAt,
    );
  }

  Future<void> _scheduleSnoozedReminder(int medicineId) async {
    final db = AppDatabase();
    final medicineList = await db.getMedicines();
    Medicine? medicine;
    for (final item in medicineList) {
      if (item.id == medicineId) {
        medicine = item;
        break;
      }
    }
    if (medicine == null) return;
    final loc = _currentLocalization();
    final snoozedTime = tz.TZDateTime.now(tz.local).add(
      const Duration(minutes: 10),
    );

    final payload = jsonEncode({
      'medicineId': medicine.id,
      'scheduledAt': snoozedTime.toLocal().toIso8601String(),
    });

    try {
      await _plugin.zonedSchedule(
        DateTime.now().millisecondsSinceEpoch & 0x7fffffff,
        medicine.name,
        medicine.dose,
        snoozedTime,
        _notificationDetails(loc),
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.inexact,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }

  NotificationDetails _notificationDetails(AppLocalizations loc) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        ticker: loc.appTitle,
        actions: [
          AndroidNotificationAction(
            _actionTaken,
            loc.notificationActionTaken,
            showsUserInterface: true,
          ),
          AndroidNotificationAction(
            _actionSnooze,
            loc.notificationActionSnooze,
            showsUserInterface: false,
          ),
          AndroidNotificationAction(
            _actionSkip,
            loc.notificationActionSkip,
            showsUserInterface: false,
          ),
        ],
      ),
      iOS: const DarwinNotificationDetails(
        categoryIdentifier: _categoryId,
      ),
    );
  }

  List<TimeOfDay> _parseTimes(String csv) {
    return csv
        .split(',')
        .map((entry) => entry.trim())
        .where((entry) => entry.isNotEmpty)
        .map((entry) {
      final parts = entry.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }).toList();
  }

  Set<int> _selectedWeekdays(int mask) {
    final selected = <int>{};
    for (var i = 0; i < 7; i++) {
      if ((mask & (1 << i)) != 0) {
        selected.add(i + DateTime.monday);
      }
    }
    return selected;
  }

  AppLocalizations _currentLocalization() {
    final platformLocale = WidgetsBinding.instance.platformDispatcher.locale;
    final locale = LocaleController().locale ?? platformLocale;
    return lookupAppLocalizations(locale);
  }

  Future<void> _requestDarwinPermissionsIfNeeded() async {
    if (Platform.isIOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      await ios?.requestPermissions(alert: true, badge: true, sound: true);
    } else if (Platform.isMacOS) {
      final mac = _plugin.resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>();
      await mac?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }
}
