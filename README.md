<div align="center">

<img src="assets/images/app_icon.jpg" width="120" style="border-radius:50%"/>

# NeuroVerse

### Adaptive Cognitive Health Platform
**Smart India Hackathon 2026 — Prototype**

*Flutter · Firebase · On-Device Q-Learning · Offline-First*

---

</div>

## Overview

**NeuroVerse** is a mobile-first, offline-capable cognitive health platform designed to help elderly patients monitor, preserve, and strengthen their cognitive abilities through engaging, scientifically-structured mini-games. It features a real-time caregiver monitoring system, on-device adaptive AI, and a role-based three-tier ecosystem for patients, caregivers, and admins.

---

## ✨ Features

### 👴 Patient Dashboard
- **Game Hub** — Four dedicated cognitive mini-games that scale in difficulty using an on-device Q-Learning engine
- **Dementia-Friendly Game Onboarding** — Clear, culturally-grounded North-East Indian visual cues and structured 3-step guides
- **In-Game Assistance (Hint Engine)** — Dementia-friendly hints across all games (distractor dimming, next-tile pathway glow, card peek, and letter clues) with hint usage analytics
- **Celebration & Rewards** — Screen-wide 3D paper confetti celebration with performance breakdown (Accuracy, Difficulty Level, Hints Used, Time Duration)
- **Progress Tab** — Live performance analytics: streaks, accuracy trends, active day logs, and daily telemetry
- **Voice Mode** — Text-to-speech instructions and gentle encouragement via `VoiceService` (TTS + STT)
- **Profile & Settings** — Personalized profiles with dark/light mode, font scaling, and cloud sync status
- **Reliable Daily Reminders** — Dual-tier exact notifications:
  - 🌅 **9:00 AM Morning Reminder** — Encourages daily morning cognitive training
  - 🌙 **7:00 PM Evening Catch-Up Reminder** — Nudges if no games have been played today (auto-cancels upon playing)

### 🧑‍⚕️ Caregiver Dashboard
- **Patient Overview** — Real-time telemetry cards showing linked patients' cognitive health score, accuracy trends, and streak status with time-aware greetings
- **Multi-Patient Task Dropdown Accordion** — Tap any linked patient card to smoothly expand and reveal their real-time cognitive tasks, accuracy %, difficulty level, and duration
- **Real-Time Cloud Sync** — Sync button with live status indicator (Green dot = synced, Orange = pending) and 2.3-second auto-closing confirmation modal
- **Smart Alerts Engine** — Automatically analyzes last 10 sessions and surfaces alerts for:
  - 🔴 *Repeated Struggle* — accuracy repeatedly below threshold
  - 🟡 *Activity Gaps* — no gameplay for 3+ days
  - 🟠 *Unusual Decline* — significant performance drop
- **Push Notifications** — Critical alerts trigger real-time local push notifications
- **Secure Linking** — Patients generate a unique 6-character `Connect Code`. Caregivers enter the code to send a request; patient accepts via notification drawer.

### 🔐 Admin Console
- Platform health dashboard with aggregated stats (active users, sessions, distributions)
- Privacy-first: no individual patient data exposed at admin level

---

## 🧠 Adaptive Intelligence (On-Device Q-Learning)

NeuroVerse includes a custom **Reinforcement Learning engine** (`QLearningService` + `AdaptiveIntelligenceService`) that runs entirely on-device:

- Tracks accuracy, completion time, and mistake count per session
- Rewards or penalizes difficulty states using a Q-table
- Adjusts the next game's difficulty **up or down** automatically
- Ensures the patient is always in the optimal *"challenge zone"* — not too easy, not too frustrating

---

## 🎮 Cognitive Games

| Game | Cognitive Domain | North-East Theme | In-Game Hint System |
|------|-----------------|------------------|---------------------|
| **Memory Match** | Short-term memory, visual recognition | Kaziranga Rhino, Hornbill, Muga Silk, Bamboo | Peek Card Reveal |
| **Pattern Path** | Sequential memory, attention span | Cherrapunji Living Root Bridges | Next-Tile Pathway Illumination |
| **Focus Finder** | Sustained attention, visual discrimination | Tea Garden, Loktak Lake, Red Panda, Brahmaputra | Distractor Dimming (fades 60% clutter) |
| **Memory Recall** | Verbal memory, word recall | Northeast Flora & Fauna Vocabulary | Initial Letter Prompts |

All games feature:
- Cultural theme badges & streamlined 3-step instructions
- Accuracy, speed, and hint metrics logged directly to Firestore & Hive
- Dynamic 3D confetti celebration on completion
- Adaptive difficulty controlled by Q-Learning

---

## 📐 Architecture

NeuroVerse is built on **Clean Architecture** — UI never talks directly to Firebase or Hive. Every interaction passes through a service layer. All dependencies are injected at startup via `MultiProvider`.

---

### 🗺️ System Overview — Who talks to what

```mermaid
flowchart TD
    USER["👤 User\nPatient · Caregiver · Admin"]

    subgraph APP["NeuroVerse Flutter App"]
        direction TB
        UI["🖥️ UI Screens\nauth · onboarding · patient\ncaegiver · admin · games"]
        PROVIDER["🔄 AppProvider\nGlobal state — theme, user info"]
        
        subgraph SERVICES["⚙️ Core Services"]
            direction LR
            AI["AdaptiveIntelligence\n+ QLearning"]
            SA["SmartAlerts\nEngine"]
            VOICE["VoiceService\nTTS + STT"]
            NOTIF["NotificationService\n+ ReminderService"]
            LINK["FirebaseLink\nService"]
            SYNC["SyncService"]
        end

        subgraph DATA["💾 Data Layer"]
            direction LR
            HIVE["Hive\nLocal DB\nworks offline"]
            FSVC["FirestoreService\nFirebaseAuthService"]
        end
    end

    subgraph CLOUD["☁️ External"]
        direction LR
        FB["Firebase Auth\n+ Firestore"]
        DEV["Device APIs\nMic · Speaker · Notifications"]
    end

    USER --> UI
    UI <--> PROVIDER
    UI --> SERVICES
    AI --> HIVE
    SYNC --> HIVE
    SYNC --> FSVC
    SA --> FSVC
    LINK --> FSVC
    VOICE --> DEV
    NOTIF --> DEV
    FSVC --> FB

    style APP fill:#061A14,stroke:#00BFA5,color:#E0F2EE
    style SERVICES fill:#0A2E24,stroke:#00897B,color:#E0F2EE
    style DATA fill:#071F19,stroke:#00695C,color:#E0F2EE
    style CLOUD fill:#020D0A,stroke:#004D40,color:#E0F2EE
```

---

### 🚶 User Journey — From Install to Playing

```mermaid
flowchart TD
    A([📲 App Launches]) --> B[Splash Screen\nDark emerald animated]
    B --> C{Already\nLogged In?}
    C -- No --> D[Auth Screen\nLogin / Sign Up]
    C -- Yes --> ROLE

    D --> E[Email Verified?]
    E -- No --> F[Verify Email\nthen proceed]
    E -- Yes --> ROLE

    F --> ROLE{Select Role}

    ROLE -- Patient --> G[Setup Profile\nGenerate Connect Code]
    ROLE -- Caregiver --> H[Setup Profile\nEnter Patient's Code]
    ROLE -- Admin --> ADMIN

    G --> PATIENT
    H --> I{Code Valid?}
    I -- Yes --> J[Patient gets\n🔔 Notification]
    J -- Accepts --> CAREGIVER
    I -- No --> H
    J -- Denies --> H

    subgraph PATIENT["👴 Patient App"]
        P1[Home\nGreeting + Daily Stats]
        P2[Game Hub\nPick a Cognitive Game]
        P3[Play Game\nAdaptive Difficulty]
        P4[Progress Tab\nAccuracy Charts + Streaks]
    end

    subgraph CAREGIVER["🧑‍⚕️ Caregiver Dashboard"]
        C1[Patient Cards\nHealth Score + Trend]
        C2[Session Timeline\nPer-patient history]
        C3[Smart Alerts\nAI-generated warnings]
    end

    subgraph ADMIN["🔐 Admin Console"]
        A1[Platform Overview]
        A2[User Stats · Analytics]
    end

    style PATIENT fill:#0A2E24,stroke:#00BFA5,color:#E0F2EE
    style CAREGIVER fill:#071F19,stroke:#00897B,color:#E0F2EE
    style ADMIN fill:#061014,stroke:#0097A7,color:#E0F2EE
```

---

### 🎮 What happens when a Patient plays a game

> This is the core loop — from pressing "Play" to data reaching the Caregiver.

```mermaid
sequenceDiagram
    actor 👴 Patient
    participant Game as 🎮 Game Screen
    participant AI as ⚙️ AdaptiveIntelligence
    participant QL as 🧠 Q-Learning Engine
    participant Hive as 💾 Hive (Local)
    participant Sync as 🔄 SyncService
    participant Cloud as ☁️ Firestore
    participant Alert as 🚨 SmartAlerts
    actor 🧑‍⚕️ Caregiver

    👴 Patient->>Game: Taps "Play Game"
    Game->>AI: What difficulty should I show?
    AI->>QL: getBestAction(currentState)
    QL-->>AI: difficulty = Level 3
    AI-->>Game: Render game at Level 3

    Note over Game: Patient plays the game...

    👴 Patient->>Game: Game ends (wins/loses)
    Game->>AI: Session result — accuracy 72%, 3 mistakes, 45s
    AI->>QL: Update Q-Table with reward (+0 / +1 / -1)
    QL-->>AI: Next difficulty = Level 2 (went down)
    AI->>Hive: Save GameSession locally

    Note over Hive,Cloud: Internet check happens in background

    Hive-->>Sync: Pending sessions found
    Sync->>Cloud: Upload sessions to Firestore

    🧑‍⚕️ Caregiver->>Alert: Open Caregiver Dashboard
    Alert->>Cloud: Fetch last 10 sessions for patient
    Cloud-->>Alert: Sessions data
    Alert-->>🧑‍⚕️ Caregiver: ⚠️ "Repeated Struggle detected"
```

---

### 🤖 How Q-Learning adapts difficulty automatically

```mermaid
flowchart LR
    START([Game Session Ends]) --> SCORE

    SCORE["📊 Measure Performance\nAccuracy · Mistakes · Time Taken"]

    SCORE --> REWARD{Accuracy?}
    REWARD -- "≥ 80%" --> R1["✅ Reward +1\nPatient doing well"]
    REWARD -- "50–79%" --> R2["➡️ Reward 0\nNeutral — stay same"]
    REWARD -- "< 50%" --> R3["❌ Reward -1\nPatient struggling"]

    R1 --> QTABLE["🧠 Update Q-Table\nQ-state gets reinforced"]
    R2 --> QTABLE
    R3 --> QTABLE

    QTABLE --> NEXT["Select best action\nfor next session"]

    NEXT --> D{Difficulty\nDecision}
    D -- "Increase" --> UP["⬆️ Harder\nMore cards / longer sequence\n/ more distractors"]
    D -- "Same" --> SAME["➡️ Keep Level\nPatient in optimal zone"]
    D -- "Decrease" --> DOWN["⬇️ Easier\nFewer cards / shorter sequence\n/ less distractors"]

    UP --> START
    SAME --> START
    DOWN --> START

    style START fill:#1B4332,stroke:#00BFA5,color:#fff
    style QTABLE fill:#0A2E24,stroke:#00897B,color:#E0F2EE
    style R1 fill:#1B4332,stroke:#2E7D32,color:#fff
    style R2 fill:#1A2A1A,stroke:#558B2F,color:#E0F2EE
    style R3 fill:#3B1414,stroke:#C62828,color:#fff
    style UP fill:#0D3B2E,stroke:#00BFA5,color:#E0F2EE
    style SAME fill:#0D3B2E,stroke:#00BFA5,color:#E0F2EE
    style DOWN fill:#0D3B2E,stroke:#00BFA5,color:#E0F2EE
```

---

### 📡 Offline-First — How data survives without internet

```mermaid
flowchart LR
    G([🎮 Game Ends]) --> H

    H["💾 ALWAYS save to Hive first\nInstant · No internet needed"]

    H --> NET{Internet\nconnected?}

    NET -- "❌ No internet" --> Q["📬 Stays in local queue\nPatient can play next game normally"]
    NET -- "✅ Online" --> S

    Q -- "Internet comes back\n(auto-detected)" --> S

    S["☁️ SyncService\nBatch uploads all pending\nsessions to Firestore"]

    S --> DONE(["✅ Caregiver can now\nsee updated data\nin their dashboard"])

    style G fill:#1B4332,stroke:#00BFA5,color:#fff
    style H fill:#0A2E24,stroke:#00897B,color:#E0F2EE
    style Q fill:#2A1A00,stroke:#F57F17,color:#FFF8E1
    style S fill:#0D3B2E,stroke:#00BFA5,color:#E0F2EE
    style DONE fill:#1B4332,stroke:#2E7D32,color:#fff
```

---

### 🗃️ Code Structure

```
lib/
│
├── main.dart                    ← App entry point. Non-blocking service init + DI setup
│
├── app/
│   ├── app.dart                 ← MaterialApp root, theme binding
│   └── theme/
│       ├── app_colors.dart      ← All color tokens (dark + light)
│       └── app_theme.dart       ← Typography, cards, inputs
│
├── core/
│   ├── models/
│   │   └── game_session.dart    ← Data model saved to Hive & Firestore
│   └── services/
│       ├── q_learning_service.dart            ← Q-table: state → action → reward
│       ├── adaptive_intelligence_service.dart ← Reads Q-table, decides difficulty
│       ├── smart_alerts_service.dart          ← Scans last 10 sessions, flags issues
│       ├── firebase_link_service.dart         ← Connect Code generation & verification
│       ├── sync_service.dart                  ← Offline queue → Firestore uploader
│       ├── notification_service.dart          ← Local push notifications
│       ├── reminder_service.dart              ← Daily reminder scheduling
│       └── voice_service.dart                 ← TTS (speak) + STT (listen)
│
├── data/
│   ├── local/
│   │   └── hive_service.dart    ← Hive init, read/write sessions offline
│   └── remote/
│       ├── firebase_auth_service.dart ← Login, signup, Google auth
│       └── firestore_service.dart     ← Read/write sessions & alerts to cloud
│
├── providers/
│   └── app_provider.dart        ← Global state (theme, current user, settings)
│
└── features/
    ├── auth/                    ← Login · Signup · Email Verify
    ├── role_selection/          ← Pick: Patient / Caregiver / Admin
    ├── onboarding/              ← Splash · Profile Setup · Connect Code
    ├── patient/
    │   ├── home/                ← Dashboard with greeting + daily stats
    │   ├── games/
    │   │   ├── game_hub/        ← Game picker screen
    │   │   ├── memory_match/    ← Card-flip game
    │   │   ├── pattern_path/    ← Simon Says sequence game
    │   │   ├── focus_finder/    ← Spot the odd-one-out
    │   │   └── memory_recall/   ← Memorize & recall word list
    │   ├── progress/            ← Live charts: accuracy, streaks, per-game stats
    │   ├── profile/             ← Name, age, connect code display
    │   ├── settings/            ← Font size, dark mode, notification prefs
    │   └── voice/               ← Voice mode with TTS instructions
    ├── caregiver/
    │   └── overview/            ← Patient cards, session timeline, smart alerts
    └── admin/
        └── dashboard/           ← Platform stats (privacy-first, aggregated only)
```



---

### 🗂️ Layer Overview

```mermaid
graph TB
    subgraph PRESENTATION["🖥️  Presentation Layer  (lib/features + lib/app)"]
        direction LR
        AUTH["Auth\n────────\nLogin · Signup\nRole Select\nEmail Verify"]
        PATIENT["Patient\n────────\nHome · Game Hub\nProgress · Profile\nVoice Mode"]
        CAREGIVER["Caregiver\n────────\nOverview\nPatient Selector\nSession Timeline"]
        ADMIN["Admin\n────────\nDashboard\nUsers · Analytics\nSettings"]
        ONBOARD["Onboarding\n────────\nSplash · Setup\nConnect Code"]
    end

    subgraph DOMAIN["⚙️  Domain Layer  (lib/core/services)"]
        direction LR
        QL["Q-Learning\nService"]
        AI["Adaptive\nIntelligence"]
        SA["Smart Alerts\nEngine"]
        VS["Voice\nService"]
        NS["Notification\nService"]
        RS["Reminder\nService"]
        FL["Firebase Link\nService"]
        SS["Sync\nService"]
    end

    subgraph DATA["💾  Data Layer  (lib/data)"]
        direction LR
        HIVE["Hive\nLocal DB"]
        FS["Firestore\nRemote DB"]
        FBAUTH["Firebase\nAuth"]
    end

    subgraph EXTERNAL["☁️  External Services"]
        FIREBASE["Firebase\nPlatform"]
        DEVICE["Device APIs\nTTS · STT · Notifications"]
    end

    PRESENTATION --> DOMAIN
    DOMAIN --> DATA
    DATA --> EXTERNAL
    VS --> DEVICE
    NS --> DEVICE
    RS --> DEVICE
    FS --> FIREBASE
    FBAUTH --> FIREBASE
    FL --> FIREBASE

    style PRESENTATION fill:#0D3B2E,stroke:#00BFA5,color:#E0F2EE
    style DOMAIN fill:#0A2E24,stroke:#00897B,color:#E0F2EE
    style DATA fill:#071F19,stroke:#00695C,color:#E0F2EE
    style EXTERNAL fill:#041510,stroke:#004D40,color:#E0F2EE
```

---

### 🗃️ Detailed File Structure

```
NeuroVerse/
│
├── android/
│   └── app/
│       ├── build.gradle.kts              # Release build config (minify/shrink disabled)
│       ├── proguard-rules.pro            # R8 keep/dontwarn rules for Flutter + Firebase
│       └── src/main/
│               ├── AndroidManifest.xml   # Permissions, launcher icon, round icon
│               └── res/
│                   └── drawable/
│                       └── launch_background.xml   # Dark emerald splash background
│
├── assets/
│   └── images/
│       ├── app_icon.jpg                  # Circular glowing brain — launcher icon
│       └── splash_bg.jpg                 # Emerald neural background for splash screen
│
└── lib/
    ├── main.dart                         # Non-blocking DI bootstrap + MultiProvider root
    │
    ├── app/
    │   ├── app.dart                      # NeuroVerseApp — MaterialApp + theme binding
    │   ├── routes/                       # Named route definitions
    │   └── theme/
    │       ├── app_colors.dart           # Central color registry (Light + Dark tokens)
    │       └── app_theme.dart            # ThemeData — typography, card, input styles
    │
    ├── core/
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
    │       └── about_neuroverse_dialog.dart        # Reusable About dialog
    │
    ├── data/
    │   ├── local/
    │   │   └── hive_service.dart          # Hive box init, CRUD for sessions & profiles
    │   └── remote/
    │       ├── firebase_auth_service.dart # Email/Password + Google Sign-In wrappers
    │       └── firestore_service.dart     # Firestore read/write for sessions & alerts
    │
    ├── providers/
    │   └── app_provider.dart             # Global ChangeNotifier (theme, user state)
    │
    └── features/
        ├── auth/                         # Login · Signup · Email Verification
        ├── role_selection/               # Role picker (Patient / Caregiver / Admin)
        ├── onboarding/
        │   ├── splash_screen.dart        # Emerald animated splash with progress bar
        │   ├── setup_profile_screen.dart # Patient profile creation + Connect Code gen
        │   ├── caregiver_setup_profile_screen.dart
        │   └── language_screen.dart
        ├── patient/
        │   ├── home/                     # Bottom nav shell + Home dashboard tab
        │   ├── games/
        │   │   ├── game_hub/             # Game selection grid
        │   │   ├── memory_match/         # Card-flip memory game
        │   │   ├── pattern_path/         # Simon-Says sequence game
        │   │   ├── focus_finder/         # Odd-one-out attention game
        │   │   ├── memory_recall/        # Word memorization + recall game
        │   │   └── common/               # Shared game widgets (timer, score bar)
        │   ├── progress/                 # Live analytics: streaks, accuracy, charts
        │   ├── profile/                  # Patient profile view & edit
        │   ├── settings/                 # Font size, dark mode, notifications
        │   └── voice/                    # Voice mode — TTS instructions + STT input
        ├── caregiver/
        │   └── overview/
        │       └── caregiver_main_screen.dart  # Patient cards, alerts, session timeline
        └── admin/
            └── dashboard/
                └── admin_main_screen.dart     # 4-tab admin: Overview, Users, Analytics, Settings
```

---

### 🔄 Data Flow: Patient Game Session

```mermaid
sequenceDiagram
    actor Patient
    participant GameScreen as Game Screen
    participant AI as AdaptiveIntelligenceService
    participant QL as QLearningService
    participant Hive as HiveService (Local)
    participant Sync as SyncService
    participant Firestore as Cloud Firestore
    participant Caregiver as Caregiver Dashboard
    participant Alerts as SmartAlertsService

    Patient->>GameScreen: Starts a game
    GameScreen->>AI: getNextDifficulty(patientId)
    AI->>QL: getBestAction(currentState)
    QL-->>AI: difficulty level
    AI-->>GameScreen: Render game at difficulty N

    Patient->>GameScreen: Completes session
    GameScreen->>AI: updateFromSession(accuracy, time, mistakes)
    AI->>QL: updateQTable(state, action, reward)
    AI->>Hive: saveSession(GameSession)

    Hive->>Sync: (on connectivity) syncPendingSessions()
    Sync->>Firestore: batch write sessions

    Caregiver->>Alerts: loadAlertsForPatient(patientId)
    Alerts->>Firestore: fetch last 10 sessions
    Alerts-->>Caregiver: SmartAlert(type, severity)
```

---

### 🤖 Q-Learning Difficulty Loop

```mermaid
flowchart LR
    A["🎮 Session Ends\naccuracy · time · mistakes"] --> B["Compute Reward\n+1 if accuracy ≥ 80%\n-1 if accuracy < 50%\n0 otherwise"]
    B --> C["Update Q-Table\nQ[s,a] ← Q[s,a] + α·δ"]
    C --> D["Select Next Action\nargmax Q[nextState, *]"]
    D --> E{"Difficulty\nChange?"}
    E -- "Increase" --> F["Level Up ⬆️\nMore cards / longer sequence"]
    E -- "Maintain" --> G["Same Level ➡️"]
    E -- "Decrease" --> H["Level Down ⬇️\nFewer cards / shorter sequence"]
    F & G & H --> A

    style A fill:#0D3B2E,stroke:#00BFA5,color:#E0F2EE
    style B fill:#0A2E24,stroke:#00897B,color:#E0F2EE
    style C fill:#0A2E24,stroke:#00897B,color:#E0F2EE
    style D fill:#0A2E24,stroke:#00897B,color:#E0F2EE
    style E fill:#071F19,stroke:#00695C,color:#E0F2EE
    style F fill:#1B4332,stroke:#00BFA5,color:#E0F2EE
    style G fill:#1B4332,stroke:#00BFA5,color:#E0F2EE
    style H fill:#1B4332,stroke:#00BFA5,color:#E0F2EE
```

---

### 🔗 Role & Linking System

```mermaid
flowchart TD
    A["👤 New User Signs Up"] --> B{"Select Role"}
    B -- "Patient" --> C["Setup Profile\nGenerate Connect Code\ne.g. A4X9T2"]
    B -- "Caregiver" --> D["Setup Profile\nEnter Patient's Connect Code"]
    B -- "Admin" --> E["Admin Console\nAggregated View Only"]

    D -- "Code Valid" --> F["🔔 Push Notification\nto Patient"]
    F -- "Patient Accepts" --> G["✅ Linked!\nCaregiver sees patient\nin their dashboard"]
    F -- "Patient Denies" --> H["❌ Request Rejected"]

    G --> I["Caregiver monitors\nreal-time sessions\n+ Smart Alerts"]

    style A fill:#0D3B2E,stroke:#00BFA5,color:#E0F2EE
    style G fill:#1B4332,stroke:#00BFA5,color:#E0F2EE
    style H fill:#3B0D0D,stroke:#BF0000,color:#FFE0E0
    style I fill:#0A2E24,stroke:#00897B,color:#E0F2EE
```

---

### 📡 Offline-First Sync Strategy

```mermaid
flowchart LR
    GAME["🎮 Game Completes"]
    HIVE["💾 Save to Hive\n(Always — instant)"]
    CHECK{"📶 Internet\nAvailable?"}
    QUEUE["📬 Stays in\nOffline Queue"]
    SYNC["☁️ SyncService\nbatch uploads to\nFirestore"]
    DONE["✅ Firestore Updated\nCaregiver can see data"]

    GAME --> HIVE --> CHECK
    CHECK -- "No" --> QUEUE
    CHECK -- "Yes" --> SYNC
    QUEUE -- "Reconnects" --> SYNC
    SYNC --> DONE

    style GAME fill:#0D3B2E,stroke:#00BFA5,color:#E0F2EE
    style HIVE fill:#0A2E24,stroke:#00897B,color:#E0F2EE
    style CHECK fill:#071F19,stroke:#00695C,color:#E0F2EE
    style QUEUE fill:#1B2E1B,stroke:#558B2F,color:#E0F2EE
    style SYNC fill:#0D3B2E,stroke:#00BFA5,color:#E0F2EE
    style DONE fill:#1B4332,stroke:#00BFA5,color:#E0F2EE
```



---

## ⚙️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.x (Dart) |
| State Management | Provider |
| Local Storage | Hive + hive_flutter |
| Cloud Backend | Firebase Auth + Cloud Firestore |
| Authentication | Firebase Auth (Email/Password + Google Sign-In) |
| Notifications | flutter_local_notifications |
| Text-to-Speech | flutter_tts |
| Speech-to-Text | speech_to_text |
| Adaptive AI | Custom Q-Learning (on-device, no server) |
| Sync | Custom SyncService (offline queue → Firestore) |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK ≥ 3.11.0
- Android device or emulator (API 21+)
- Firebase project with Auth + Firestore enabled

### Setup

**1. Clone and install dependencies**
```bash
git clone https://github.com/your-org/NeuroVerse.git
cd NeuroVerse
flutter pub get
```

**2. Firebase Configuration**
```bash
# Copy the example and fill in your Firebase keys
cp android/app/google-services.example.json android/app/google-services.json
```
- Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
- Enable **Email/Password** and **Google Sign-In** under Authentication
- Enable **Cloud Firestore** in test mode
- Generate SHA-1 / SHA-256 fingerprints: `gradlew signingReport`
- Add fingerprints to your Firebase Android app and download `google-services.json`

**3. Run in debug mode**
```bash
flutter run
```

**4. Build release APK**
```bash
flutter build apk --split-per-abi
# Output: build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

---

## 🛡️ Security

| Feature | Implementation |
|---------|---------------|
| Secret Management | `google-services.json` is gitignored; example template provided |
| Rate Limiting | `too-many-requests` Firebase exceptions caught and surfaced to UI |
| Email Verification | Enforced at signup; unverified accounts are blocked |
| Password Recovery | "Forgot Password?" email flow |
| Connect Code Expiry | 6-character codes are single-use and stored per-patient |
| Offline Resilience | All game sessions stored locally first; Firestore sync only on connectivity |

---

## 📱 App Icon & Theming

- **Icon:** 3D glowing synaptic brain on a deep emerald background — no white borders, seamless circular adaptive icon on all Android launchers
- **Theme:** Dark emerald (`#001B17`) primary, teal-cyan accent (`#00BFA5`), with glassmorphism cards and subtle micro-animations
- **Accessibility:** High-contrast text, adjustable font sizes, voice narration for all game instructions

---

## 📋 Firestore Data Model

```
users/{uid}
  ├── role: "patient" | "caregiver" | "admin"
  ├── name, email, age, profileImageUrl
  ├── connectCode          # Patients only
  ├── linkedPatients[]     # Caregivers only
  └── gameSessions/
        └── {sessionId}
              ├── gameType, difficulty, accuracy
              ├── timeTaken, mistakes, timestamp
              └── syncedAt

alerts/{alertId}
  ├── patientId, caregiverId
  ├── type: "repeated_struggle" | "activity_gap" | "unusual_decline"
  └── timestamp, isRead
```

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Commit changes: `git commit -m "feat: add your feature"`
4. Push and open a Pull Request

---

<div align="center">

Built with ❤️ for **Smart India Hackathon 2026**

*Empowering caregivers. Engaging patients. Preserving cognition.*

</div>
