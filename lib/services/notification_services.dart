import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/medication.dart';
import '../models/appointments.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin plugin = FlutterLocalNotificationsPlugin();

  // Notification channel details required by Android 8.0+
  static const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'health_reminders_channel',
    'Health Reminders',
    channelDescription: 'Reminders for medication doses and upcoming appointments',
    importance: Importance.max,
    priority: Priority.high,
  );

  static const NotificationDetails notificationDetails = NotificationDetails(
    android: androidDetails,
  );

  // Initialize timezone data, plugin settings, and request Android permissions
  Future<void> init() async {
    tz.initializeTimeZones();
    final TimezoneInfo currentTimeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(currentTimeZone.identifier));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await plugin.initialize(settings: initSettings);

    // Request notification & exact alarm permissions
    final androidPlugin = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  //Cancels old alerts and reschedules all active doses & upcoming visits
  Future<void> syncAllReminders({
    required List<Medication> medications,
    required List<Appointment> appointments,
  }) async {
    await plugin.cancelAll();

    int notificationId = 1;

    // Schedule today's remaining medication doses
    final now = tz.TZDateTime.now(tz.local);
    final todayWeekday = now.weekday;

    for (final med in medications) {
      if (!med.isActive || !med.scheduledDays.contains(todayWeekday)) continue;

      for (final dose in med.doses) {
        if (!dose.reminderEnabled || dose.isTaken) continue;

        final scheduledTime = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          dose.time.hour,
          dose.time.minute,
        );

        // Only schedule if the dose time hasn't passed yet today
        if (scheduledTime.isAfter(now)) {
          await plugin.zonedSchedule(
            id: notificationId++,
            title: 'Time for ${med.name}',
            body: 'Take ${med.dosage}',
            scheduledDate: scheduledTime,
            notificationDetails: notificationDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    }

    // Schedule reminders 1 hour before upcoming appointments
    for (final app in appointments) {
      if (app.status != AppointmentStatus.upcoming || app.dateTime == null) continue;

      final reminderTime = tz.TZDateTime.from(
        app.dateTime!.subtract(const Duration(hours: 1)),
        tz.local,
      );

      if (reminderTime.isAfter(now)) {
        await plugin.zonedSchedule(
          id: notificationId++,
          title: 'Upcoming Visit: ${app.docName}',
          body: '${app.appointmentType ?? 'Appointment'} in 1 hour',
          scheduledDate: reminderTime,
          notificationDetails: notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }
  }

  // Instant test notification so you can verify permissions right away
  Future<void> showTestNotification() async {
    await plugin.show(
      id: 0,
      title: 'Reminders Active',
      body: 'Your medication and appointment alerts are set up!',
      notificationDetails: notificationDetails,
    );
  }
}