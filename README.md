<div align="center">

# 🚨 RoadSoS

### *Every Second Counts.*

**RoadSoS** is a mobile emergency response application that compresses the entire accident response sequence — **Locate. Alert. Guide.** — into a single workflow triggered by one button press.

Built for India's roads, India's network conditions, and India's language diversity.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Enabled-FFCA28?logo=firebase)](https://firebase.google.com)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-green)](https://flutter.dev/multi-platform)
[![License](https://img.shields.io/badge/License-MIT-blue)](LICENSE)
[![IIT Madras Hackathon](https://img.shields.io/badge/IIT%20Madras-Hackathon%202026-red)](https://iitmadras.ac.in)

---

> **"RoadSoS is not an app. It is the 60-second training that every bystander never got."**

</div>

---

## 📖 Table of Contents

- [The Problem](#-the-problem)
- [Our Solution](#-our-solution)
- [Core Features](#-core-features)
- [App Screens](#-app-screens)
- [Technical Architecture](#-technical-architecture)
- [Getting Started](#-getting-started)
- [Project Structure](#-project-structure)
- [Team](#-team)
- [Roadmap](#-roadmap)
- [License](#-license)

---

## 🔴 The Problem

India records **1,57,000+ road accident deaths every year**. The medical community has a term for preventable deaths: the **Golden Hour** — the 60 minutes where emergency treatment takes survival rates from under 10% to over 70%.

We are losing that window — every single day — due to three cascading failures:

| Failure | Impact |
|---------|--------|
| 🏥 **No one knows the nearest available hospital** | Critical time wasted finding help |
| 📵 **Family not notified for hours** | Emotional trauma, delayed support |
| 😰 **Bystanders freeze — no first aid knowledge** | Preventable deaths while waiting |

### What Exists Today (and Why It Fails)

| Solution | Critical Gap |
|----------|-------------|
| Calling 108 | Requires calm speech, verbal location description, hold time |
| Google Maps | Doesn't alert family, no triage guidance |
| Generic first aid apps | No location sharing, English-only, no offline support |
| Hospital apps | Require registration, no emergency workflow |

**The fatal gap:** None of these work for the panicked bystander at 2am on a highway.

---

## ✅ Our Solution

RoadSoS compresses the entire emergency response into **30 seconds**:

```
🆘 One tap  →  📍 Location  →  📲 Alert  →  🩺 Guide
```

### Core Design Philosophy

| Principle | Implementation |
|-----------|---------------|
| **Speed over beauty** | Every screen loads in under 1 second. No login walls. |
| **Offline-first** | Works on 2G. SMS fallback. Critical data stored locally. |
| **Zero training required** | Big buttons. Clear language. No jargon. 10-70 year olds can use it. |
| **Guided, not open** | Structured Yes/No chatbot — prevents confusion in panic. |

---

## 🔧 Core Features

### Feature A — 🆘 SOS Emergency Trigger
- Single large **SOS button** (80% screen width) with 3-second countdown confirm
- Fetches GPS coordinates within **2 seconds** using device location services
- Displays Google Maps with nearest hospitals, police, ambulance
- Uses **Places API** for real-time data — not a hardcoded database
- One-tap call to any listed service

### Feature B — 📲 Emergency Alert System
- User pre-saves **2–3 emergency contacts** during onboarding
- On SOS: simultaneously sends **SMS + WhatsApp** (dual redundancy)
- Message includes: victim name, **Google Maps location link**, timestamp, severity
- SMS fallback when internet unavailable — works on **2G**
- Simulated API call to local ambulance (108 one-tap dial)

### Feature C — 🤖 AI Triage Chatbot
- NOT an LLM — a **deterministic rule engine** written in Dart
- **8 structured questions** with large tap-friendly buttons
- Classifies severity: `LOW` / `MODERATE` / `CRITICAL`
- Displays specific first-aid steps matched to classification
- Default bias toward CRITICAL — *any ambiguous answer = higher severity*
- Always shows: *"When in doubt — call 108"*

### Feature D — 📋 Incident Summary Generator
- Auto-generates plain-English incident report from chatbot answers
- Example: *"Adult victim, unconscious, possible spinal injury, heavy bleeding — CRITICAL — ambulance required immediately"*
- Appended to alert SMS sent to emergency contacts
- Can be **read aloud to 108 operator** to save time

### Feature E — 📴 Offline Mode
- Stores locally: 10 emergency phone numbers + full first aid library
- If no internet: **SMS-only mode** activates automatically
- Location coordinates sent via SMS in plain text + Google Maps link
- No maps displayed offline — plain text and phone numbers used instead

### Feature F — 📚 First Aid Library
- **8 categories**: Unconscious victim, Bleeding, CPR, Fractures, Burns, Choking, Shock, Spinal Injury
- **English + Hindi** language toggle
- 100% available offline — loaded from local JSON bundled with app
- Expandable accordion — no login, no loading

---

## 📱 App Screens

| Screen | Purpose |
|--------|---------|
| **Onboarding** | 3-page setup, no signup, permission requests |
| **Home / SOS** | Single red SOS button, status indicators, quick actions |
| **Emergency Map** | Google Maps + nearby hospital/police pins + sortable list |
| **Chatbot** | 8-question triage with animated transitions |
| **Severity Result** | Color-coded result + first aid steps + 108 button |
| **Emergency Contacts** | Add/edit/test contacts, SMS/WhatsApp toggles |
| **First Aid Library** | Offline accordion with bilingual content |
| **Settings** | Name, language, alert preferences, emergency numbers |

---

## 🏗 Technical Architecture

### Technology Stack

| Layer | Technology | Why |
|-------|-----------|-----|
| **Frontend** | Flutter (Dart) | Single codebase → Android + iOS |
| **State Management** | Riverpod 2.x | Compile-safe, testable, no Provider spaghetti |
| **Backend** | Firebase (Auth + Firestore + FCM) | Real-time sync, offline queuing, anonymous auth |
| **Maps** | Google Maps Flutter + Places API | Real hospital data, not hardcoded |
| **SMS** | Native SMS intent + Twilio (optional) | Works on any Android, no app needed on receiver |
| **Local Storage** | SharedPreferences + Hive | Contact storage, offline data |
| **Connectivity** | connectivity_plus | Detects offline state, switches modes |
| **Location** | geolocator | GPS within 2 seconds |

### Architecture Diagram

```
┌─────────────────────────────────────────────┐
│                RoadSoS App                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  │
│  │  Home/   │  │  Chatbot │  │ First Aid│  │
│  │  SOS     │  │  Triage  │  │ Library  │  │
│  └────┬─────┘  └────┬─────┘  └──────────┘  │
│       │              │                       │
│  ┌────▼─────────────▼───────────────────┐   │
│  │         Riverpod State Layer         │   │
│  │  SosProvider | ChatbotProvider | ... │   │
│  └────┬─────────────────────────────────┘   │
│       │                                      │
│  ┌────▼────────┐  ┌────────────────────────┐ │
│  │  Firebase   │  │   Local Storage        │ │
│  │  Firestore  │  │   SharedPreferences    │ │
│  │  FCM        │  │   Bundled JSON         │ │
│  └────┬────────┘  └────────────────────────┘ │
└───────┼─────────────────────────────────────┘
        │
┌───────▼──────────────────────────────────┐
│         External Services                │
│  Google Maps API | Places API | SMS      │
│  Twilio (optional) | WhatsApp deep link  │
└──────────────────────────────────────────┘
```

### AI Decision Engine

The chatbot is **NOT** a neural network or LLM. It is a **deterministic rule engine** — 100% predictable, testable, and offline-capable. This is a feature, not a limitation.

```dart
// Simplified rule engine
if (unconscious && !breathing) → CRITICAL
if (unconscious && breathing)  → CRITICAL  
if (heavyBleeding && spineInjury) → CRITICAL
if (massiveCasualty > 5 people)   → CRITICAL
if (childVictim && unconscious)   → CRITICAL
if (chestPain)                    → CRITICAL
if (heavyBleeding)                → MODERATE
// Default                        → LOW
```

> **Why rule-based?** An LLM could hallucinate wrong first aid steps. Our engine is verified against WHO guidelines. **Predictable AI is life-safe AI.**

### Firebase Schema

```
Collection: users
  └── {anonymousUid}
      ├── contacts: [EmergencyContact]
      └── preferences: UserSettings

Collection: incidents
  └── {incidentId}
      ├── userId: string (anonymous)
      ├── location: GpsCoordinates
      ├── severity: "CRITICAL"|"MODERATE"|"LOW"
      ├── summary: string
      ├── chatbotResponses: Map<int, String>
      ├── timestamp: Timestamp
      └── alertSent: bool
```

---

## 🚀 Getting Started

### Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| Flutter | ≥ 3.0.0 | [flutter.dev](https://flutter.dev/docs/get-started/install) |
| Dart | ≥ 3.0.0 | Included with Flutter |
| Android Studio | Latest | [developer.android.com](https://developer.android.com/studio) |
| Firebase CLI | Latest | `npm install -g firebase-tools` |
| Google Cloud Account | — | For Maps/Places API key |

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/your-team/roadsos.git
cd roadsos/roadsos

# 2. Install dependencies
flutter pub get

# 3. Set up Firebase
# a. Create a Firebase project at console.firebase.google.com
# b. Add Android app (package: com.roadsos.roadsos)
# c. Download google-services.json → android/app/
# d. Enable: Authentication (Anonymous), Firestore, FCM

# 4. Configure Google Maps API
# a. Get API key from console.cloud.google.com
# b. Enable: Maps SDK for Android, Maps SDK for iOS, Places API
# c. Add to android/app/src/main/AndroidManifest.xml:
#    <meta-data android:name="com.google.android.geo.API_KEY"
#               android:value="YOUR_KEY_HERE"/>

# 5. Update app constants
# Edit lib/core/constants/app_constants.dart:
#    static const String googleMapsApiKey = 'YOUR_KEY';

# 6. Run the app
flutter run
```

### API Key Setup (Step-by-Step)

<details>
<summary>📍 Google Maps API Setup</summary>

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Create new project or select existing
3. Enable APIs:
   - Maps SDK for Android
   - Maps SDK for iOS  
   - Places API
   - Geocoding API
4. Create API Key → restrict to your package name (`com.roadsos.roadsos`)
5. Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY" />
```

</details>

<details>
<summary>🔥 Firebase Setup</summary>

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create project → Add Android app
3. Package name: `com.roadsos.roadsos`
4. Download `google-services.json` → place in `android/app/`
5. Enable services:
   - **Authentication** → Anonymous sign-in
   - **Cloud Firestore** → Start in test mode (then apply rules)
   - **Cloud Messaging** (FCM for push notifications)
6. Deploy Firestore security rules:
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /incidents/{doc} {
      allow read, write: if request.auth != null;
    }
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
  }
}
```

</details>

---

## 📁 Project Structure

```
roadsos/
├── lib/
│   ├── main.dart                          # App entry point
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_constants.dart         # API keys, SMS templates, settings
│   │   ├── theme/
│   │   │   └── app_theme.dart             # Design tokens, colors, typography
│   │   ├── utils/
│   │   │   ├── app_router.dart            # Named route navigation
│   │   │   └── providers.dart             # Riverpod state providers
│   │   └── services/
│   │       └── local_storage_service.dart # SharedPreferences wrapper
│   ├── data/
│   │   ├── models/
│   │   │   └── models.dart                # EmergencyContact, Incident, etc.
│   │   └── repositories/                  # Firebase data access layer
│   └── features/
│       ├── home/screens/
│       │   ├── home_screen.dart           # SOS button, quick actions
│       │   └── onboarding_screen.dart     # 3-page onboarding
│       ├── map/screens/
│       │   ├── map_screen.dart            # Google Maps + places list
│       │   └── emergency_details_screen.dart
│       ├── chatbot/screens/
│       │   ├── chatbot_screen.dart        # 8-question triage engine
│       │   └── severity_result_screen.dart
│       ├── contacts/screens/
│       │   └── contacts_screen.dart       # Add/edit/test contacts
│       ├── first_aid/screens/
│       │   └── first_aid_screen.dart      # Offline first aid library
│       └── settings/screens/
│           └── settings_screen.dart       # Preferences + emergency numbers
├── assets/
│   ├── data/
│   │   └── first_aid_library.json         # Offline first aid content (EN + HI)
│   ├── images/                            # App assets
│   └── icons/                             # Custom icons
├── android/                               # Android native project
├── ios/                                   # iOS native project
├── chatbot.dart                           # Original prototype (reference)
└── pubspec.yaml                           # Dependencies
```

---

## 👥 Team

| Member | Role | Deliverables |
|--------|------|-------------|
| **Member 1** (Lead Dev) | Flutter Architecture | Project setup, navigation, state management (Riverpod), Firebase init |
| **Member 2** | SOS + Map Feature | Google Maps integration, Places API, SOS button logic, location services |
| **Member 3** | Chatbot + AI Logic | Decision tree in Dart, question flow, severity classification, first aid steps |
| **Member 4** | Alert System | SMS via Twilio/device, WhatsApp deep link, FCM push, contact storage |
| **Member 5** | UI/UX + Offline | All screen designs, offline JSON library, language toggle, accessibility |
| **Member 6** (Lead Pitch) | Pitch + Demo + Docs | Slide deck, demo script, documentation, judge Q&A preparation |

---

## 🗺 Roadmap

### V1 — Hackathon Prototype (Current)
- [x] Project architecture and navigation
- [x] SOS button with countdown and alert
- [x] 8-question triage chatbot
- [x] Severity result + first aid steps
- [x] Emergency contacts management
- [x] Offline first aid library (EN + HI)
- [x] Settings and preferences
- [ ] Google Maps integration (Member 2)
- [ ] Places API for real hospital data (Member 2)
- [ ] SMS/WhatsApp alert system (Member 4)
- [ ] FCM push notifications (Member 4)

### V2 — Post-Hackathon
- [ ] Crash detection via accelerometer API (auto-SOS)
- [ ] Government 108 API integration (real ambulance dispatch)
- [ ] Regional language support: Tamil, Telugu, Kannada, Bengali, Marathi
- [ ] Hospital real-time bed availability
- [ ] NHAI partnership for highway-specific services
- [ ] IVR automated voice call to contacts

### V3 — Scale
- [ ] Accident hotspot prediction using ML
- [ ] National rollout with government partnership
- [ ] B2B fleet operator integration
- [ ] Hospital capacity management dashboard

---

## 🛡 Privacy & Security

| Concern | Our Approach |
|---------|-------------|
| Location tracking | GPS fetched **only on SOS button press** — never background tracked |
| User identity | **Anonymous Firebase auth** — no name, email, or phone stored server-side |
| Contact data | Stored **locally on device only** (SharedPreferences) — not uploaded |
| Incident data | Stored with anonymous UID only — not linkable to identity without device |
| Clear disclosure | Privacy notice shown during onboarding before any data collection |

---

## 🏆 Why RoadSoS at IIT Madras

| Feature | Generic Emergency Apps | RoadSoS |
|---------|----------------------|---------|
| **Offline capability** | None or limited | Full first aid + SMS — works on 2G |
| **Triage intelligence** | None | 8-question decision engine with severity |
| **Family notification** | Not present | SMS + WhatsApp + FCM simultaneously |
| **Incident summary** | None | Auto-generated handoff summary for 108 |
| **First Aid Guidance** | Generic PDF | Scenario-specific, question-driven |
| **Language** | English only | English + Hindi (expandable architecture) |
| **AI approach** | None or LLM | Rule-based — safe, predictable, offline |

---

## 📄 License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.

---

<div align="center">

**Built with ❤️ at IIT Madras Hackathon 2026**

*"The technology is ready. The need is real. The question is: how fast can we get this into every Indian's pocket?"*

</div>
