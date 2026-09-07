import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reminder_model.dart';
import 'notification_service.dart';

class ReminderService {
  static final ReminderService _instance = ReminderService._internal();
  factory ReminderService() => _instance;
  ReminderService._internal();

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  // In-memory registry of scheduled notification IDs per reminder: reminderId -> Set<int>
  final Map<String, Set<int>> _scheduledAlarmIds = {};

  Future<void> init() async {
    // Ensure notifications and timezone system are ready
    try {
      await _notificationService.init();
    } catch (e) {
      debugPrint('ReminderService init notice: $e');
    }
  }

  /// One-time sync on patient app open:
  /// 1. Fetches active reminders from Firestore (users/{patientId}/reminders where isActive == true)
  /// 2. Cancels obsolete or removed alarms
  /// 3. Computes exact upcoming slots from preserved startDateTime to endDateTime
  /// 4. Schedules native Android exact alarms with exactAllowWhileIdle and sound
  /// 5. Strictly prevents duplicate alarms via deterministic notification IDs
  Future<void> syncAndSchedulePatientReminders(String patientId) async {
    if (patientId.isEmpty) return;

    try {
      debugPrint('Starting one-time Reminder sync for patient: $patientId');
      final querySnapshot = await _firestore
          .collection('users')
          .doc(patientId)
          .collection('reminders')
          .where('isActive', isEqualTo: true)
          .get();

      final List<ReminderModel> activeReminders = querySnapshot.docs
          .map((doc) => ReminderModel.fromFirestore(doc))
          .where((r) => r.status != ReminderStatus.expired)
          .toList();

      final activeReminderIds = activeReminders.map((r) => r.id).toSet();

      // 1. Cancel alarms for any reminder that is no longer active or was deleted
      final List<String> remindersToCancel = _scheduledAlarmIds.keys
          .where((id) => !activeReminderIds.contains(id))
          .toList();

      for (final id in remindersToCancel) {
        await cancelReminderAlarms(id);
      }

      // 2. Schedule upcoming slots for each active reminder
      for (final reminder in activeReminders) {
        await _scheduleSlotsForReminder(reminder);
      }

      debugPrint(
        'Reminder sync completed. Active reminders synced: ${activeReminders.length}',
      );
    } catch (e) {
      debugPrint('Error syncing patient reminders from Firestore: $e');
    }
  }

  /// Calculates upcoming slots starting from preserved startDateTime and registers exact alarms
  Future<void> _scheduleSlotsForReminder(ReminderModel reminder) async {
    // First cancel any existing registered alarms for this reminder to avoid duplicates
    final existingIds = _scheduledAlarmIds[reminder.id] ?? <int>{};
    for (final notifId in existingIds) {
      await _notificationService.cancelNotification(notifId);
    }
    existingIds.clear();

    // Get up to 7 days of upcoming slots based on startDateTime and repeatGapHours
    final slots = reminder.getScheduledSlots(maxDays: 7, maxSlots: 35);
    if (slots.isEmpty) return;

    final title = _buildNotificationTitle(reminder);
    final body = _buildNotificationBody(reminder);

    for (final slot in slots) {
      // Deterministic notification ID derived from reminder.id and slot timestamp
      final int notifId =
          (reminder.id.hashCode ^ slot.millisecondsSinceEpoch).abs() %
          100000000;

      await _notificationService.scheduleExactAlarm(
        id: notifId,
        title: title,
        body: body,
        scheduledDate: slot,
        payload: 'reminder:${reminder.id}',
      );

      existingIds.add(notifId);
    }

    _scheduledAlarmIds[reminder.id] = existingIds;
    debugPrint(
      'Scheduled ${existingIds.length} exact alarms for reminder: ${reminder.title} (${reminder.id})',
    );
  }

  /// Cancels all scheduled local alarms for a given reminder
  Future<void> cancelReminderAlarms(String reminderId) async {
    final ids = _scheduledAlarmIds.remove(reminderId);
    if (ids != null) {
      for (final notifId in ids) {
        await _notificationService.cancelNotification(notifId);
      }
      debugPrint('Cancelled ${ids.length} alarms for reminder: $reminderId');
    }
  }

  /// Saves or updates a reminder in Firestore
  Future<void> saveReminder(ReminderModel reminder) async {
    try {
      await _firestore
          .collection('users')
          .doc(reminder.patientId)
          .collection('reminders')
          .doc(reminder.id)
          .set(reminder.toMap(), SetOptions(merge: true));

      // If active, schedule locally on this device as well
      if (reminder.isActive && reminder.status != ReminderStatus.expired) {
        await _scheduleSlotsForReminder(reminder);
      } else {
        await cancelReminderAlarms(reminder.id);
      }
    } catch (e) {
      debugPrint('Error saving reminder to Firestore: $e');
      rethrow;
    }
  }

  /// Toggles reminder active status in Firestore
  Future<void> toggleReminderActive(
    String patientId,
    String reminderId,
    bool isActive,
  ) async {
    try {
      await _firestore
          .collection('users')
          .doc(patientId)
          .collection('reminders')
          .doc(reminderId)
          .update({'isActive': isActive});

      if (!isActive) {
        await cancelReminderAlarms(reminderId);
      } else {
        final doc = await _firestore
            .collection('users')
            .doc(patientId)
            .collection('reminders')
            .doc(reminderId)
            .get();
        if (doc.exists) {
          final reminder = ReminderModel.fromFirestore(doc);
          await _scheduleSlotsForReminder(reminder);
        }
      }
    } catch (e) {
      debugPrint('Error toggling reminder status: $e');
      rethrow;
    }
  }

  /// Deletes a reminder from Firestore and cancels any scheduled alarms
  Future<void> deleteReminder(String patientId, String reminderId) async {
    try {
      await _firestore
          .collection('users')
          .doc(patientId)
          .collection('reminders')
          .doc(reminderId)
          .delete();

      await cancelReminderAlarms(reminderId);
    } catch (e) {
      debugPrint('Error deleting reminder: $e');
      rethrow;
    }
  }

  /// Stream of reminders for a patient from Firestore
  Stream<List<ReminderModel>> getPatientRemindersStream(String patientId) {
    if (patientId.isEmpty) return const Stream.empty();
    return _firestore
        .collection('users')
        .doc(patientId)
        .collection('reminders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReminderModel.fromFirestore(doc))
              .toList(),
        );
  }

  String _buildNotificationTitle(ReminderModel reminder) {
    switch (reminder.type) {
      case ReminderType.medicine:
        final name = reminder.medicineName?.isNotEmpty == true
            ? reminder.medicineName!
            : reminder.title;
        return 'Medicine Reminder: $name 💊';
      case ReminderType.hydration:
        return 'Hydration Reminder 💧';
      case ReminderType.dailyActivity:
        return 'Daily Brain Training 🧠';
    }
  }

  String _buildNotificationBody(ReminderModel reminder) {
    switch (reminder.type) {
      case ReminderType.medicine:
        final dose = reminder.doseQuantity?.isNotEmpty == true
            ? reminder.doseQuantity!
            : 'prescribed dose';
        String meal = '';
        if (reminder.mealTiming != null) {
          switch (reminder.mealTiming!) {
            case MealTiming.beforeMeal:
              meal = ' (Before Meal)';
              break;
            case MealTiming.afterMeal:
              meal = ' (After Meal)';
              break;
            case MealTiming.withMeal:
              meal = ' (With Meal)';
              break;
            case MealTiming.noMeal:
              break;
          }
        }
        return 'Time to take $dose of ${reminder.medicineName ?? reminder.title}$meal. Stay healthy!';
      case ReminderType.hydration:
        final amount = reminder.waterQuantity?.isNotEmpty == true
            ? reminder.waterQuantity!
            : 'a glass of water';
        return 'Time to drink $amount. Regular hydration keeps your mind fresh and energized!';
      case ReminderType.dailyActivity:
        return 'Time for your daily cognitive exercises! Spend 3 minutes to keep your mind sharp.';
    }
  }
}
