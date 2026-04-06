# SafeSound: AI Elderly Sound Safety System

An AI-based mobile application built with Flutter that monitors elderly safety using sound and voice analysis. The system detects falls, emergency voice commands, and inactivity through continuous background audio monitoring, sending real-time alerts to caregivers.

## Project Structure

```
safesound/
├── lib/
│   ├── main.dart                  # App entry point, Firebase init, routing
│   ├── models/
│   │   ├── app_user.dart          # User model (guardian/elder)
│   │   ├── elder_profile.dart     # Health info, medications, contacts
│   │   ├── alert.dart             # Alert model (fall, voice, inactivity, SOS)
│   │   └── monitoring_status.dart # Real-time monitoring state
│   ├── services/
│   │   ├── auth_service.dart      # Firebase Auth + pairing logic
│   │   ├── database_service.dart  # Firestore + Realtime DB operations
│   │   ├── audio_detection_service.dart  # Audio capture + AI detection
│   │   ├── alert_service.dart     # Alert lifecycle + SOS escalation
│   │   └── notification_service.dart     # FCM + local notifications
│   ├── providers/
│   │   └── auth_provider.dart     # Auth state management
│   ├── screens/
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   ├── register_screen.dart
│   │   │   └── pairing_screen.dart
│   │   ├── guardian/              # Caregiver app screens
│   │   │   ├── guardian_dashboard.dart
│   │   │   ├── elder_profile_screen.dart
│   │   │   ├── alert_history_screen.dart
│   │   │   └── settings_screen.dart
│   │   └── safesound/            # Elder app screens
│   │       ├── elder_home_screen.dart
│   │       └── contacts_screen.dart
│   ├── widgets/
│   │   ├── gradient_header.dart
│   │   └── status_card.dart
│   └── utils/
│       ├── app_colors.dart
│       ├── app_theme.dart
│       └── constants.dart
├── android/
│   └── app/src/main/AndroidManifest.xml
├── firestore.rules
├── firestore.indexes.json
├── database.rules.json
├── firebase.json
└── pubspec.yaml
```

## Tech Stack

- **Flutter** (Dart) — Cross-platform mobile UI
- **Firebase Auth** — User authentication
- **Cloud Firestore** — User profiles, alerts, pairings
- **Firebase Realtime Database** — Low-latency monitoring status
- **Firebase Cloud Messaging** — Push notifications
- **TensorFlow Lite** — On-device fall sound classification (CNN)
- **Sherpa-ONNX** — Offline speech recognition (Zipformer INT8)
- **Provider** — State management

## Setup Instructions

### Prerequisites
1. Flutter SDK 3.24+ installed
2. Android Studio / VS Code with Flutter extensions
3. A Firebase project created at https://console.firebase.google.com

### Step 1: Clone & Install Dependencies

```bash
git clone <your-repo-url>
cd safesound
flutter pub get
```

### Step 2: Firebase Configuration

1. Go to Firebase Console → Your Project → Project Settings
2. Add an Android app with package name: `com.safesound.app`
3. Download `google-services.json` and place it in `android/app/`
4. Add an iOS app (if needed) and download `GoogleService-Info.plist`
5. Enable these Firebase services:
   - **Authentication** → Email/Password sign-in
   - **Cloud Firestore** → Create database
   - **Realtime Database** → Create database
   - **Cloud Messaging** → Enabled by default

### Step 3: Deploy Firebase Rules

```bash
npm install -g firebase-tools
firebase login
firebase init  # Select your project
firebase deploy --only firestore:rules,database
firebase deploy --only firestore:indexes
```

### Step 4: Run the App

```bash
# Run on connected device or emulator
flutter run

# Build APK
flutter build apk --release
```

## Key Features

### Guardian App (Caregiver)
- Real-time safety dashboard showing elder status
- Push notifications for all alert types
- Alert history with acknowledge/resolve actions
- Elder health profile (blood type, medications, conditions)
- One-tap call to elder
- Notification settings with quiet hours

### Safe Sound App (Elder)
- Large SOS emergency button
- 24/7 background sound monitoring
- Emergency contact list with quick call
- Simple, elderly-friendly interface

### Detection Modules
- **Fall Detection** — CNN model classifies impact sounds >75 dB
- **Voice Command** — Sherpa-ONNX recognizes "HELP", "EMERGENCY" keywords
- **Inactivity** — Timer alerts if silence >2 minutes below 30 dB

### SOS Escalation
If a guardian doesn't acknowledge an alert within 60 seconds, the system automatically escalates by calling emergency contacts and sending SMS with GPS coordinates.

## TODO: AI Model Integration

The `audio_detection_service.dart` has placeholder hooks for:

1. **TFLite Fall Detection Model**: Train a CNN on fall sound datasets, convert to TFLite, and place the `.tflite` file in `assets/models/`. Update the `_analyzeFallSound()` method to use `tflite_flutter`.

2. **Sherpa-ONNX Speech Recognition**: Download the Zipformer Transducer INT8 model from sherpa-onnx releases. Place model files in `assets/models/` and update `_analyzeVoiceCommand()` to initialize and use the recognizer.

## Architecture

```
┌─────────────────────────────────────────────────┐
│                 Flutter App (Dart)                │
├───────────────┬──────────────┬───────────────────┤
│   Guardian UI │   Auth/Nav   │   Elder UI        │
├───────────────┴──────────────┴───────────────────┤
│              Provider (State Mgmt)                │
├──────────────────────────────────────────────────┤
│  AuthService │ DatabaseService │ AlertService     │
│  AudioDetectionService │ NotificationService      │
├──────────────────────────────────────────────────┤
│  Firebase Auth │ Firestore │ RTDB │ FCM          │
├──────────────────────────────────────────────────┤
│  TFLite (CNN) │ Sherpa-ONNX (ASR) │ Microphone  │
└──────────────────────────────────────────────────┘
```

## Department
Computer Science and Engineering, Royal College of Engineering and Technology (RCET)
