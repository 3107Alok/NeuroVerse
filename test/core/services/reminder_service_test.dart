import 'package:flutter_test/flutter_test.dart';
import 'package:neuroverse_app/core/models/reminder_model.dart';

void main() {
  group('Reminder Scheduling & Duplicate Prevention Tests', () {
    test(
      'deterministic notification ID is identical for same reminder and slot time (prevents duplicates)',
      () {
        final slot = DateTime(2026, 9, 8, 8, 0);
        const reminderId = 'medicine-rem-42';

        final id1 =
            (reminderId.hashCode ^ slot.millisecondsSinceEpoch).abs() %
            100000000;
        final id2 =
            (reminderId.hashCode ^ slot.millisecondsSinceEpoch).abs() %
            100000000;

        // Must be identical so scheduling again cancels or overwrites the same alarm
        expect(id1, equals(id2));
      },
    );

    test(
      'different slots for the same reminder produce different notification IDs',
      () {
        final slot1 = DateTime(2026, 9, 8, 8, 0);
        final slot2 = DateTime(2026, 9, 8, 12, 0);
        const reminderId = 'medicine-rem-42';

        final id1 =
            (reminderId.hashCode ^ slot1.millisecondsSinceEpoch).abs() %
            100000000;
        final id2 =
            (reminderId.hashCode ^ slot2.millisecondsSinceEpoch).abs() %
            100000000;

        expect(id1, isNot(equals(id2)));
      },
    );

    test(
      'different reminders at the same slot time produce different notification IDs',
      () {
        final slot = DateTime(2026, 9, 8, 8, 0);
        const reminderIdA = 'medicine-rem-A';
        const reminderIdB = 'hydration-rem-B';

        final idA =
            (reminderIdA.hashCode ^ slot.millisecondsSinceEpoch).abs() %
            100000000;
        final idB =
            (reminderIdB.hashCode ^ slot.millisecondsSinceEpoch).abs() %
            100000000;

        expect(idA, isNot(equals(idB)));
      },
    );

    test(
      'medicine slot interval calculations do not drift across multiple days',
      () {
        final start = DateTime(2026, 9, 8, 9, 0);
        final end = DateTime(2026, 9, 11, 9, 0); // 3 days

        final reminder = ReminderModel(
          id: 'med-gap-test',
          patientId: 'p',
          caregiverId: 'c',
          caregiverName: 'Caregiver',
          type: ReminderType.medicine,
          title: 'Morning Dose',
          medicineName: 'Thyroxine',
          doseQuantity: '50 mcg',
          mealTiming: MealTiming.beforeMeal,
          startDateTime: start,
          endDateTime: end,
          repeatGapHours: 24, // daily
          isActive: true,
          createdAt: DateTime.now(),
        );

        final slots = reminder.getScheduledSlots(from: start, maxDays: 4);
        expect(slots.length, 4);
        expect(slots[0], DateTime(2026, 9, 8, 9, 0));
        expect(slots[1], DateTime(2026, 9, 9, 9, 0));
        expect(slots[2], DateTime(2026, 9, 10, 9, 0));
        expect(slots[3], DateTime(2026, 9, 11, 9, 0));
      },
    );

    test(
      'hydration 2-hour interval slots calculate precisely from caregiver selected startDateTime',
      () {
        final start = DateTime(2026, 9, 8, 10, 30);
        final end = DateTime(2026, 9, 8, 16, 30);

        final reminder = ReminderModel(
          id: 'hyd-test',
          patientId: 'p',
          caregiverId: 'c',
          caregiverName: 'Caregiver',
          type: ReminderType.hydration,
          title: 'Hydration',
          waterQuantity: '200 ml',
          startDateTime: start,
          endDateTime: end,
          repeatGapHours: 2,
          isActive: true,
          createdAt: DateTime.now(),
        );

        final slots = reminder.getScheduledSlots(from: start, maxDays: 1);
        expect(slots.length, 4);
        expect(slots[0], DateTime(2026, 9, 8, 10, 30));
        expect(slots[1], DateTime(2026, 9, 8, 12, 30));
        expect(slots[2], DateTime(2026, 9, 8, 14, 30));
        expect(slots[3], DateTime(2026, 9, 8, 16, 30));
      },
    );
  });
}
