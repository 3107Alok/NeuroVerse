import io

def update_readme():
    filepath = r"d:\NeuroVerse\README.md"
    with io.open(filepath, "r", encoding="utf-8") as f:
        content = f.read()

    # 1. Update Caregiver features
    target_cg = """### 🧑‍⚕️ Caregiver Dashboard
- **Dual & Multi-Caregiver Support** — Multiple family members or nurses can simultaneously link to a single patient's profile using the secure 6-character `Connect Code`.
- **Consent-Driven Handshake** — Connection requests arrive in the patient's in-app Notification Drawer, requiring patient review and approval before linking.
- **Patient Overview** — Real-time telemetry cards showing linked patients' cognitive health score, accuracy trends, and streak status with time-aware greetings.
- **Multi-Patient Task Dropdown Accordion** — Tap any linked patient card to smoothly expand and reveal their real-time cognitive tasks, accuracy %, difficulty level, and duration.
- **Real-Time Cloud Sync** — Sync button with live status indicator (Green dot = synced, Orange = pending) and 2.3-second auto-closing confirmation modal.
- **Direct Game & Health Reminders** — Instantly send high-priority push notifications and in-app alerts to one or multiple linked patients to prompt daily brain exercises, hydration, or medication routines.
- **Smart Alerts Engine** — Automatically analyzes last 10 sessions and surfaces alerts for:
  - 🔴 *Repeated Struggle* — accuracy repeatedly below threshold (>20% plunge).
  - 🟡 *Activity Gaps* — no gameplay for 48+ hours.
  - 🟠 *Unusual Decline* — significant performance or reaction-time deviation.
- **Push Notifications** — Critical alerts trigger real-time local push notifications."""

    replacement_cg = """### 🧑‍⚕️ Caregiver Dashboard
- **Dual & Multi-Caregiver Support** — Multiple family members or nurses can simultaneously link to a single patient's profile using the secure 6-character `Connect Code`.
- **Consent-Driven Handshake** — Connection requests arrive in the patient's in-app Notification Drawer, requiring patient review and approval before linking.
- **Patient Overview & Live Telemetry** — Real-time telemetry cards showing linked patients' cognitive health score, accuracy trends, active days consistency, and streak status with time-aware greetings.
- **Multi-Patient Task Dropdown Accordion** — Tap any linked patient card to smoothly expand and reveal their real-time cognitive tasks, accuracy %, difficulty level, and duration.
- **Direct Game & Health Reminders Hub** — Quick action card positioned prominently above recent cognitive sessions. Allows caregivers to send instant interactive notifications to individual patients or batch-alert all patients via the `Select All` toggle. Features 4 categorized alerts:
  - 🧠 *Brain Exercises* — Reminds patient to complete daily cognitive training games.
  - 💧 *Hydration Reminder* — Gentle nudges to drink water throughout the day.
  - 💊 *Daily Medication* — Timely medication adherence reminders.
  - 🌟 *Wellness Check-In* — Thoughtful check-ins to monitor patient emotional well-being.
- **Real-Time Cloud Sync** — Sync button with live status indicator (Green dot = synced, Orange = pending) and 2.3-second auto-closing confirmation modal.
- **Smart Alerts Engine** — Automatically analyzes last 10 sessions and surfaces alerts for:
  - 🔴 *Repeated Struggle* — accuracy repeatedly below threshold (>20% plunge).
  - 🟡 *Activity Gaps* — no gameplay for 48+ hours.
  - 🟠 *Unusual Decline* — significant performance or reaction-time deviation.
- **Push Notifications** — Critical alerts trigger real-time local push notifications with senior-safe haptic patterns."""

    # 2. Update File Structure for assets and core
    target_assets = """├── assets/
│   └── images/
│       ├── app_icon.jpg                  # Circular glowing brain — launcher icon
│       └── splash_bg.jpg                 # Emerald neural background for splash screen"""

    replacement_assets = """├── assets/
│   ├── audio/
│   │   └── voice/                        # Studio audio assets for 6 languages (en, hi, bn, as, mni, miz)
│   └── images/
│       ├── app_icon.jpg                  # Circular glowing brain — launcher icon
│       └── splash_bg.jpg                 # Emerald neural background for splash screen"""

    target_core = """    ├── core/
    │   ├── models/
    │   │   └── game_session.dart         # GameSession model (Hive @HiveType)
    │   ├── services/
    │   │   ├── q_learning_service.dart           # Q-table, state-action rewards
    │   │   ├── adaptive_intelligence_service.dart # Maps session outcome → difficulty
    │   │   ├── smart_alerts_service.dart          # Analyzes last-N sessions, emits alerts
    │   │   ├── firebase_link_service.dart         # Connect Code generation & verification
    │   │   ├── notification_service.dart          # flutter_local_notifications wrapper
    │   │   ├── reminder_service.dart              # Daily reminder scheduling
    │   │   ├── sync_service.dart                  # Offline queue → Firestore batch sync
    │   │   └── voice_service.dart                 # FlutterTTS + SpeechToText wrapper
    │   └── widgets/
    │       └── about_neuroverse_dialog.dart        # Reusable About dialog"""

    replacement_core = """    ├── core/
    │   ├── localization/
    │   │   └── app_translations.dart             # Complete 224+ key translations across 6 NE Indian languages
    │   ├── models/
    │   │   └── game_session.dart                 # GameSession model (Hive @HiveType)
    │   ├── services/
    │   │   ├── q_learning_service.dart           # Q-table, state-action rewards
    │   │   ├── adaptive_intelligence_service.dart # Maps session outcome → difficulty
    │   │   ├── smart_alerts_service.dart          # Analyzes last-N sessions, emits alerts
    │   │   ├── firebase_link_service.dart         # Connect Code generation & verification
    │   │   ├── notification_service.dart          # flutter_local_notifications wrapper
    │   │   ├── reminder_service.dart              # Daily reminder scheduling
    │   │   ├── sync_service.dart                  # Offline queue → Firestore batch sync
    │   │   └── voice_service.dart                 # FlutterTTS + SpeechToText wrapper
    │   └── widgets/
    │       ├── about_neuroverse_dialog.dart        # Reusable About dialog
    │       └── active_days_dialog.dart             # 14-day interactive activity & streak calendar"""

    if target_cg in content:
        content = content.replace(target_cg, replacement_cg)
        print("Updated Caregiver section.")
    else:
        print("Target CG not found.")

    if target_assets in content:
        content = content.replace(target_assets, replacement_assets)
        print("Updated assets section.")
    else:
        print("Target assets not found.")

    if target_core in content:
        content = content.replace(target_core, replacement_core)
        print("Updated core section.")
    else:
        print("Target core not found.")

    with io.open(filepath, "w", encoding="utf-8") as f:
        f.write(content)
    print("README.md written successfully.")

if __name__ == "__main__":
    update_readme()
