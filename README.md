<div align="center">

<img src="assets/images/app_icon.jpg" width="120" style="border-radius:50%"/>

# NeuroVerse

### Adaptive Cognitive Health Platform
**Smart India Hackathon 2026 — Prototype**

*Flutter · Firebase · On-Device Q-Learning · Offline-First*

[![License: MIT](https://img.shields.io/badge/License-MIT-00796B.svg)](LICENSE)

---

</div>

## Overview

**NeuroVerse** is a mobile-first, offline-capable cognitive health platform designed to help elderly patients monitor, preserve, and strengthen their cognitive abilities through engaging, scientifically-structured mini-games. It features a real-time caregiver monitoring system, on-device adaptive AI, and a role-based three-tier ecosystem for patients, caregivers, and admins.

---

## ✨ Features

### 👴 Patient Dashboard
- **Game Hub** — Four dedicated cognitive mini-games (**Card Match**, **Pattern Path**, **Object Finder**, **Face Recall**) that scale in difficulty dynamically using an on-device Q-Learning engine (automatically lowering difficulty when patients struggle to eliminate frustration).
- **100% Multilingual Parity (6 Languages)** — Complete support for English, Hindi, Bengali, Assamese, Manipuri, and Mizo with 224+ keys and zero-restart reactive re-rendering.
- **Dementia-Friendly Game Onboarding** — Clear, culturally-grounded North-East Indian visual cues and structured 3-step guides with studio-grade Indian neural voice narration.
- **In-Game Assistance (Hint Engine)** — Dementia-friendly hints across all games (distractor dimming, next-tile pathway glow, card peek, and photo cues) with hint usage analytics.
- **Celebration & Rewards** — Screen-wide 3D paper confetti celebration with performance breakdown (Accuracy, Difficulty Level, Hints Used, Time Duration).
- **Progress Tab & Active Days Dialog** — Live performance analytics: streaks, accuracy trends, 14-day interactive activity calendar, and daily telemetry.
- **Hybrid Edge-First Voice Assistant** — Hands-free continuous conversational loop (auto-listens after speech), instant microphone barge-in interruption, studio Indian neural voice audio across 6 languages, automatic multilingual keyword detection, and compassionate emotional triage for geriatric anxiety.
- **Profile & Settings** — Personalized profiles with dark/light mode, independent App Display vs. Voice Assistant language selection, sound effects toggle, and cloud sync status.
- **Reliable Daily Reminders & Quiet Hours Guard** — Programmatic suppression between 10:00 PM and 7:00 AM, exact Asia/Kolkata (IST +5:30) timezone scheduling:
  - 🌅 **9:00 AM Morning Reminder** — Encourages daily morning cognitive training.
  - 🌙 **7:00 PM Evening Catch-Up Reminder** — Nudges if no games have been played today (auto-cancels as soon as workout is played).
  - 🌐 **Offline Multilingual Localization (6 Languages)** — Notifications for medication, hydration, and brain exercises automatically adapt to the patient's selected regional language (English, Hindi, Bengali, Assamese, Manipuri, Mizo) without cloud latency or logic disruption.

### 🧑‍⚕️ Caregiver Dashboard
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
- **Push Notifications** — Critical alerts trigger real-time local push notifications with senior-safe haptic patterns.

### 🔐 Admin Console
- Platform health dashboard with aggregated stats (active users, sessions, distributions).
- Privacy-first: no individual patient data exposed at admin level.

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
| **Card Match** | Short-term memory, visual recognition | Kopou Orchid & Assam Tea Estates Edition | Peek Card Reveal |
| **Pattern Path** | Sequential memory, attention span | Cherrapunji Living Root Bridges Trail | Next-Tile Pathway Illumination |
| **Object Finder** | Visual working memory, object recall | Northeast Cultural & Heritage Image Cards | Card Highlight Prompt |
| **Face Recall** | Facial recognition, biographical memory | Family & Heritage Album (Caregiver-uploaded) | Distractor Dimming & Replay Clue |

All games feature:
- Cultural theme badges & streamlined 3-step instructions narrated in natural Indian voice
- Full starting screen audio narration (`intro_*`) across all 6 languages with zero duplicacy
- Accuracy, speed, and hint metrics logged directly to Firestore & Hive
- Dynamic 3D confetti celebration on completion
- Adaptive difficulty controlled by on-device Q-Learning

---

## 📐 Architecture

NeuroVerse is built on **Clean Architecture** — UI never talks directly to Firebase or Hive. Every interaction passes through a service layer. All dependencies are injected at startup via `MultiProvider`.

---

### 🗺️ System Overview — Who talks to what

```mermaid
flowchart TD
    %% Roles & Actors
    subgraph USERS["👥 Actors & User Personas"]
        P["👴 Elderly Patient\n(Visual and Voice UX)"]
        CG1["🧑‍⚕️ Primary Caregiver\n(Telemetry and Alerts)"]
        CG2["👨‍👩‍👧 Secondary Caregiver\n(Shared Family Loop)"]
        DOC["🏥 Clinical Triage\n(NIMHANS/AIIMS Sandbox)"]
    end

    %% TIER 1: Presentation & Client Tier
    subgraph TIER1["📱 TIER 1: PRESENTATION & CLIENT TIER (Flutter 3.x)"]
        direction TB
        UI_PATIENT["🎮 Patient Cognitive Suite\n• Card Match • Pattern Path\n• Object Finder • Face Recall"]
        UI_VOICE["🗣️ Voice AI Companion\n• Edge-TTS Audio Assets\n• Dynamic STT Keyword Triage"]
        UI_CG["📊 Caregiver Dashboard\n• 6-Char Connect Code Pairing\n• Live Compliance Heatmaps"]
        PROVIDER["⚡ Reactive State Hub (AppProvider)\n• Global State and Optimistic Cache\n• Senior Accessibility & Font Scaler"]
    end

    %% TIER 2: On-Device Intelligent Engine
    subgraph TIER2["🧠 TIER 2: ON-DEVICE INTELLIGENCE & OFFLINE VAULT"]
        direction TB
        QL["🤖 Adaptive Q-Learning RL Engine\nState: Accuracy / Latency / Mistakes\nAction: Difficulty Adjust (-1, 0, +1)"]
        TELEMETRY["📈 Longitudinal Biomarker Logger\n• Reaction Variance • Hesitation Spikes\n• Hint Dependency Curves"]
        NOTIF["⏰ Smart Notification Scheduler\n• Asia/Kolkata (IST) Zone-Aware\n• 10 PM - 7 AM Quiet-Hours Gate"]
        HIVE[("🗄️ Encrypted Hive Local Storage\n• 100% Offline Game Sessions\n• Secure Patient Profile Vault")]
    end

    %% TIER 3: Cloud Backend & Health Registry
    subgraph TIER3["☁️ TIER 3: CLOUD BACKEND & HEALTHCARE INTEGRATION"]
        direction TB
        AUTH["🔐 Firebase Auth & IAM\n• Phone OTP • Google OAuth\n• Strict Role and Consent Guard"]
        FIRESTORE[("🔥 Cloud Firestore NoSQL\n• /users • /linkRequests\n• /game_sessions • /smart_alerts")]
        FUNCTIONS["⚡ Serverless Cloud Functions\n• Cognitive Drift Evaluator\n• Automated Emergency Push (FCM)"]
        ABDM["🇮🇳 ABDM & FHIR Gateway\n• Ayushman Bharat ABHA ID Linking\n• Standardized Longitudinal EHR Export"]
    end

    %% Flow Connections
    P --> UI_PATIENT & UI_VOICE
    CG1 & CG2 --> UI_CG
    DOC -.-> ABDM

    UI_PATIENT & UI_VOICE <--> PROVIDER
    UI_CG <--> PROVIDER

    PROVIDER -->|Telemetry Stream| QL
    PROVIDER -->|Micro-Events| TELEMETRY
    PROVIDER <-->|Local Read/Write| HIVE
    NOTIF -->|Adherence Triggers| P

    QL -->|Optimal Flow Adjustment| UI_PATIENT
    TELEMETRY -->|Biomarker Packets| HIVE

    HIVE <-->|"Bi-Directional SyncService<br/>Auto-Retry and Exponential Backoff"| FIRESTORE
    AUTH -->|Security Token| FIRESTORE
    FIRESTORE -->|Real-Time Triggers| FUNCTIONS
    FUNCTIONS -->|Smart Alerts| UI_CG
    FIRESTORE -.->|Aggregated Clinical Export| ABDM

    %% Style Classes
    classDef clientStyle fill:#061A14,stroke:#00BFA5,stroke-width:2px,color:#E0F2EE;
    classDef aiStyle fill:#0A2E24,stroke:#10B981,stroke-width:2px,color:#E0F2EE;
    classDef cloudStyle fill:#020D1A,stroke:#3B82F6,stroke-width:2px,color:#E0F2EE;
    classDef storageStyle fill:#071F19,stroke:#00897B,stroke-width:2px,color:#E0F2EE;
    classDef actorStyle fill:#0F172A,stroke:#64748B,stroke-width:1.5px,color:#F8FAFC;

    class UI_PATIENT,UI_VOICE,UI_CG,PROVIDER clientStyle;
    class QL,TELEMETRY,NOTIF aiStyle;
    class AUTH,FUNCTIONS,ABDM cloudStyle;
    class HIVE,FIRESTORE storageStyle;
    class P,CG1,CG2,DOC actorStyle;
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
│   ├── audio/
│   │   └── voice/                        # Studio audio assets for 6 languages (en, hi, bn, as, mni, miz)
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
    │       └── active_days_dialog.dart             # 14-day interactive activity & streak calendar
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
        │   │   ├── memory_match/         # Card-flip memory game (Card Match)
        │   │   ├── pattern_path/         # Simon-Says sequence game (Pattern Path)
        │   │   ├── face_recall/          # Caregiver family album recognition game (Face Recall)
        │   │   ├── memory_recall/        # Heritage object memorization & recall game (Object Finder)
        │   │   └── common/               # Shared game widgets (timer, score bar, intro screen)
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
| Connect Code Resilience | 6-character unique codes with timeout protection, zero-stall fallback, and auto-repair |
| Email Verification Reload | Real-time Firebase token reload (`user.reload()`) upon manual email sign-in |
| Profile Completeness Guard | Strict role & name checks prevent incomplete profiles from bypassing onboarding |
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

## 📑 Technical Documentation & SIH 2026 Deliverables

NeuroVerse includes complete, publication-grade documentation and pitch deck materials:

1. **[NeuroVerse Comprehensive App Report (`.docx`)](file:///d:/NeuroVerse/NeuroVerse_Comprehensive_App_Report.docx)**
   - Complete technical and clinical system report (30+ pages equivalent in Word).
   - Covers in-depth: Patient features, 4 cognitive domains, on-device Q-learning formulation, dual-caregiver tele-monitoring, hybrid edge voice evolution, quiet-hours notification engine, post-game telemetry schema, longitudinal dataset value for predictive AI, and 100% multilingual parity (6 regional languages).

2. **[NeuroVerse SIH 2026 Pitch Deck (`.docx`)](file:///d:/NeuroVerse/NeuroVerse_SIH_2026_Pitch_Deck.docx)**
   - 7-Slide presentation blueprint for the Smart India Hackathon jury.
   - Includes: Problem & Indian demographic reality, proposed ecosystem, system design & ASCII architecture diagram, technical innovations & USPs, scientific research foundations with real academic citations (Stern, Lampit et al., Alladi et al., Schulz & Sherwood), and ABDM/clinical validation roadmap.

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Commit changes: `git commit -m "feat: add your feature"`
4. Push and open a Pull Request

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

<div align="center">

Built with ❤️ for **Smart India Hackathon 2026**

*Empowering caregivers. Engaging patients. Preserving cognition.*

</div>
