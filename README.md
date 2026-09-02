# NeuroVerse - Smart India Hackathon 2026 Prototype

NeuroVerse is an offline-first, adaptive cognitive gaming platform built for elderly patients to monitor, preserve, and enhance their cognitive abilities through engaging gameplay. It features a robust **three-tier role ecosystem** (Patient, Caregiver, Admin), a secure 6-character linking system, and an on-device Q-Learning algorithm that dynamically adjusts game difficulty based on real-time performance metrics.

## Key Features

### 1. Three-Tier Ecosystem
- **Patient Mode:** An elderly-friendly, distraction-free UI to play cognitive games and track personal progress. Includes a Daily Reminder notification system to encourage adherence.
- **Caregiver Dashboard:** A dedicated dashboard for caregivers to monitor linked patients.
  - **Secure Linking:** Patients generate a unique, random **6-character Connect Code** (e.g., `A4X9T2`). Caregivers simply enter this code to send a connection request, which the patient accepts via a push notification.
  - **Smart Alerts:** An AI engine analyzes the patient's last 10 sessions. If it detects "Repeated Struggle" (low accuracy), "Activity Gaps" (no gameplay for 3 days), or "Unusual Decline", it generates alerts. Critical alerts trigger real-time **push notifications** to the caregiver's device.
- **Admin Console:** A high-level, privacy-first dashboard that displays platform health, aggregated active user statistics, and language/accessibility distribution without exposing sensitive individual patient gameplay data.

### 2. Adaptive Intelligence (Q-Learning)
- The app uses an on-device Reinforcement Learning algorithm (`QLearningService`) to track user accuracy, completion time, and mistakes.
- It seamlessly adjusts difficulty up or down to ensure the patient is always appropriately challenged without feeling frustrated.
   
### 3. Offline-First Architecture
- Built with **Hive** for fast, local storage.
- Patients can play all games entirely offline.
- A `SyncService` queues game sessions and synchronizes them to Firebase automatically when an internet connection is detected.

### 4. Elderly-Friendly UI & Voice Integration
- Built with a central `AppColors` registry ensuring a cohesive, accessible theme across Light and Dark modes.
- High-contrast colors, large typography, and simple navigation.
- `VoiceService` (TTS) speaks instructions and encouragement aloud (e.g., "Find all the matching pairs!").

### 5. Four Core Cognitive Games
- **Memory Match:** Card flipping to find matching pairs (scales from 4 to 22 cards).
- **Pattern Path:** A "Simon Says" sequence memory game (scales in grid size and sequence length).
- **Focus Finder:** Spot the odd-one-out in a grid of identical items.
- **Memory Recall:** Memorize a list of words and pick them out from distractors.

## Security & Reliability 🛡️
- **Authentication Resilience:** The Login/Signup flows are fully responsive (handling keyboard overflows) and gracefully handle offline states via custom dialogs.
- **Firebase Rate Limiting:** Built-in safeguards catch `too-many-requests` exceptions to prevent brute-force bot attacks.
- **Email Verification & Password Recovery:** Secure email verification on signup, along with a "Forgot Password?" flow to maintain account integrity.
- **Secrets Management:** The repository strictly excludes sensitive API keys. A template `google-services.example.json` is provided for seamless team onboarding.

## Project Structure (Clean Architecture)

```
lib/
├── app/                  # Theme, Colors (AppColors), routing, and app root
├── core/                 # Q-Learning logic, Voice service, Notifications, Smart Alerts
├── data/                 # Offline Hive service, Firebase/Firestore services
├── features/             
│   ├── admin/            # 4-Tab Admin dashboard (Overview, Users, Analytics, Settings)
│   ├── caregiver/        # Smart alerts and linked patient monitoring
│   ├── patient/          # Home, Game Hub, Progress, Profile, and all Mini-Games
│   ├── onboarding/       # Setup profiles and generate Share Codes
│   └── auth/             # Authentication, Security handling, & Role Entry
├── providers/            # Global state management
└── main.dart             # Dependency Injection setup
```

## How to Run the App

1. Ensure you have the Flutter SDK installed.
2. Clone this repository and navigate to the root directory.
3. Fetch dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app on an emulator or physical device:
   ```bash
   flutter run
   ```

## Firebase & Push Notifications Setup
The app utilizes Firebase Auth, Firestore, and `flutter_local_notifications`.
1. Create a project in Firebase Console.
2. Generate your SHA-1 and SHA-256 keys (using `gradlew signingReport`) and add them to your Firebase Android app config.
3. Download the `google-services.json` file. 
4. **Important for Collaboration:** Rename `android/app/google-services.example.json` to `google-services.json` and replace the dummy keys with your actual Firebase project keys. (The actual JSON is ignored via `.gitignore` for security).
5. Ensure you have granted Notification permissions on Android 13+ devices to receive Daily Reminders and Caregiver Alerts.
