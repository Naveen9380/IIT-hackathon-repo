# RoadSoS — Complete Implementation Plan & Deployment Guide

**IIT Madras Hackathon 2026 | Team of 6 | Flutter + Firebase**

---

## Table of Contents
1. [Tech Stack](#1-tech-stack)
2. [Folder Structure](#2-folder-structure)
3. [Team Task Breakdown](#3-team-task-breakdown)
4. [48-Hour Build Timeline](#4-48-hour-build-timeline)
5. [Phase-by-Phase Implementation](#5-phase-by-phase-implementation)
6. [API Integration Guide](#6-api-integration-guide)
7. [Firebase Setup](#7-firebase-setup)
8. [Testing Checklist](#8-testing-checklist)
9. [Deployment Guide](#9-deployment-guide)
10. [Edge Cases & Solutions](#10-edge-cases--solutions)

---

## 1. Tech Stack

| Layer | Choice | Reason |
|-------|--------|--------|
| App framework | Flutter 3.x (Dart) | Single codebase for Android + iOS |
| State management | Riverpod 2.x | Type-safe, testable, no context drilling |
| Backend | Firebase (Firestore + Auth + FCM) | Offline-first, real-time, anonymous auth |
| Maps | google_maps_flutter + Places API | Real hospital data, not hardcoded |
| SMS | Native SMS intent + url_launcher | Works on any Android, no app needed on receiver |
| Local storage | SharedPreferences + bundled JSON | Contact storage, offline first aid |
| Connectivity | connectivity_plus | Detects 2G/offline, switches modes |
| Location | geolocator | GPS in under 2 seconds |

---

## 2. Folder Structure

```
roadsos/
├── lib/
│   ├── main.dart                          # App entry point, Firebase init
│   ├── core/
│   │   ├── constants/app_constants.dart   # API keys, SMS templates
│   │   ├── theme/app_theme.dart           # Design tokens, colors, typography
│   │   ├── utils/app_router.dart          # Named route navigation
│   │   ├── utils/providers.dart           # All Riverpod state providers
│   │   └── services/local_storage_service.dart
│   ├── data/
│   │   └── models/models.dart             # All data models
│   └── features/
│       ├── home/screens/
│       │   ├── home_screen.dart           # SOS button + quick actions
│       │   └── onboarding_screen.dart     # 3-page onboarding
│       ├── map/screens/
│       │   ├── map_screen.dart            # Google Maps + places list
│       │   └── emergency_details_screen.dart
│       ├── chatbot/screens/
│       │   ├── chatbot_screen.dart        # 8-question triage engine
│       │   └── severity_result_screen.dart
│       ├── contacts/screens/contacts_screen.dart
│       ├── first_aid/screens/first_aid_screen.dart
│       └── settings/screens/settings_screen.dart
├── assets/data/first_aid_library.json     # Offline first aid (EN + HI)
├── android/app/src/main/AndroidManifest.xml
└── pubspec.yaml
```

---

## 3. Team Task Breakdown

### ✅ Member 1 — Flutter Architecture (COMPLETE)

**Delivered:**
- `lib/main.dart` — Entry point, Firebase init, Riverpod ProviderScope, portrait lock
- `lib/core/constants/app_constants.dart` — All app constants and SMS templates
- `lib/core/theme/app_theme.dart` — Full dark theme with MNC-grade design tokens
- `lib/core/utils/app_router.dart` — Named route navigation with fade transitions
- `lib/core/utils/providers.dart` — Riverpod providers: SOS, Chatbot, Contacts, Settings
- `lib/core/services/local_storage_service.dart` — SharedPreferences singleton
- `lib/data/models/models.dart` — EmergencyContact, Incident, NearbyPlace, etc.
- All 8 screens scaffolded and wired with navigation
- `assets/data/first_aid_library.json` — Complete offline first aid library (EN + HI)

---

### 🔲 Member 2 — SOS + Map Feature

**Files to create:** `lib/core/services/places_service.dart`
**Files to modify:** `lib/features/map/screens/map_screen.dart` (replace placeholder)

**Step 1: PlacesService**

```dart
// lib/core/services/places_service.dart
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import '../../data/models/models.dart';
import '../constants/app_constants.dart';

class PlacesService {
  final _dio = Dio();

  Future<List<NearbyPlace>> fetchNearbyPlaces({
    required double lat,
    required double lng,
    required PlaceType type,
  }) async {
    final res = await _dio.get(
      'https://maps.googleapis.com/maps/api/place/nearbysearch/json',
      queryParameters: {
        'location': '$lat,$lng',
        'radius': 10000,
        'type': type.apiType,
        'key': AppConstants.googleMapsApiKey,
      },
    );
    final results = res.data['results'] as List;
    return results
        .map((r) => _parse(r, lat, lng, type))
        .toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  }

  NearbyPlace _parse(Map r, double lat, double lng, PlaceType type) {
    final loc = r['geometry']['location'];
    final dist = Geolocator.distanceBetween(lat, lng, loc['lat'], loc['lng']) / 1000;
    return NearbyPlace(
      placeId: r['place_id'],
      name: r['name'],
      address: r['vicinity'] ?? '',
      latitude: loc['lat'],
      longitude: loc['lng'],
      distanceKm: dist,
      type: type,
    );
  }
}
```

**Step 2: AndroidManifest.xml**
```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.SEND_SMS"/>

<application>
  <meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
</application>
```

**Step 3: Replace MapScreen placeholder**
```dart
// Replace the Container placeholder in map_screen.dart with:
GoogleMap(
  initialCameraPosition: CameraPosition(
    target: LatLng(widget.latitude!, widget.longitude!),
    zoom: 14.0,
  ),
  markers: _buildMarkers(places),
  myLocationEnabled: true,
  myLocationButtonEnabled: true,
  onMapCreated: (controller) => _mapController = controller,
)
```

---

### 🔲 Member 4 — Alert System

**File to create:** `lib/core/services/alert_service.dart`

```dart
// lib/core/services/alert_service.dart
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_constants.dart';
import '../../data/models/models.dart';

class AlertService {
  AlertService._();
  static final instance = AlertService._();

  Future<void> sendSosAlerts({
    required List<EmergencyContact> contacts,
    required GpsCoordinates? coords,
    required String userName,
    required bool isOnline,
    String severity = 'Assessing...',
    String summary = 'Triage in progress',
  }) async {
    final time = _timestamp();
    for (final c in contacts) {
      final body = _buildBody(coords, userName, time, severity, summary, isOnline);
      if (c.smsEnabled) await _sms(c.phone, body);
      if (c.whatsAppEnabled && isOnline) await _whatsApp(c.phone, body);
    }
  }

  Future<void> _sms(String phone, String body) async {
    final uri = Uri(scheme: 'sms', path: phone, queryParameters: {'body': body});
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _whatsApp(String phone, String body) async {
    final num = phone.replaceAll(RegExp(r'[^\d]'), '');
    final uri = Uri.parse('https://wa.me/$num?text=${Uri.encodeComponent(body)}');
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  String _buildBody(GpsCoordinates? c, String name, String time,
      String severity, String summary, bool online) {
    if (c != null) {
      return AppConstants.smsTemplateOnline
          .replaceAll('{name}', name)
          .replaceAll('{mapsLink}', c.mapsUrl)
          .replaceAll('{time}', time)
          .replaceAll('{severity}', severity)
          .replaceAll('{summary}', summary);
    }
    return AppConstants.smsTemplateOffline
        .replaceAll('{name}', name)
        .replaceAll('{lat}', '0').replaceAll('{lng}', '0')
        .replaceAll('{time}', time);
  }

  String _timestamp() {
    final n = DateTime.now();
    return '${n.day}/${n.month}/${n.year} ${n.hour}:${n.minute.toString().padLeft(2, '0')}';
  }
}
```

---

## 4. 48-Hour Build Timeline

| Time Block | Goal | Owner | Checkpoint |
|------------|------|-------|-----------|
| Hour 0–4 | Setup & architecture | Member 1 | ✅ Done — all screens run |
| Hour 4–10 | SOS + Map feature | Member 2 | SOS → location → map pins |
| Hour 10–14 | Alert system | Member 4 | SMS received by test contact |
| Hour 14–18 | UI polish + offline | Member 5 | All screens polished |
| Hour 18–22 | Integration | All | Full happy path works |
| Hour 22–28 | Testing + fixing | All | 10 edge cases handled |
| Hour 28–36 | Demo prep | Member 6 | Slides + demo rehearsed 3× |
| Hour 36–48 | Buffer + submission | All | APK built + video recorded |

---

## 5. Phase-by-Phase Implementation

### Phase 1: Verify Foundation
```bash
cd road-safety_iit-hackathon/roadsos
flutter pub get
flutter run
# Verify: onboarding → home → chatbot → contacts all navigate correctly
```

### Phase 2: Firebase Setup (1 hour)
```bash
dart pub global activate flutterfire_cli
flutterfire configure
# Selects your Firebase project, writes firebase_options.dart
# Then uncomment Firebase init lines in main.dart
```

### Phase 3: Maps + Location (Member 2, 4 hours)
1. Add `google-services.json` → `android/app/`
2. Add Maps API key to `AndroidManifest.xml`
3. Implement `PlacesService`
4. Replace MapScreen placeholder with real GoogleMap widget

### Phase 4: SMS Alerts (Member 4, 2 hours)
1. Create `AlertService`
2. Wire to `_firesSos()` in `home_screen.dart` — replace the existing `_sendAlerts()` call
3. Test SMS to own phone

### Phase 5: Polish (Member 5, 4 hours)
1. Download Inter font from fonts.google.com → `assets/fonts/`
2. Verify all screens match design system
3. Test language toggle EN ↔ HI in First Aid Library

---

## 6. API Integration Guide

### Google Maps Platform

| API | Purpose | Free Tier |
|-----|---------|-----------|
| Maps SDK for Android | Display map | 28,000 loads/month |
| Places API (Nearby Search) | Hospital/police pins | $32/1000 (hackathon = free range) |
| Geocoding API | Address from GPS | $5/1000 |

**Setup:**
1. [console.cloud.google.com](https://console.cloud.google.com) → New Project
2. Enable: Maps SDK for Android, Places API, Geocoding API
3. APIs & Services → Credentials → Create API Key
4. Restrict key to package: `com.roadsos.roadsos`

### Firebase (Spark Plan — All Free)

| Service | Free Limit | Our Usage |
|---------|-----------|-----------|
| Firestore reads | 50,000/day | ~100/demo |
| Firestore writes | 20,000/day | ~10/demo |
| Auth (anonymous) | Unlimited | 1/device |
| FCM push | Unlimited | Alert backup |

---

## 7. Firebase Setup

### Console Setup
1. [console.firebase.google.com](https://console.firebase.google.com) → New Project (`roadsos-hackathon`)
2. Add Android app → Package: `com.roadsos.roadsos`
3. Download `google-services.json` → `android/app/`

### Enable Services
- **Authentication** → Sign-in methods → Anonymous → Enable
- **Cloud Firestore** → Create database → **Start in test mode**
- **Cloud Messaging** → Auto-enabled

### Firestore Security Rules
```javascript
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

---

## 8. Testing Checklist

### Pre-Demo Technical
- [ ] App launches without crash
- [ ] SOS button triggers within 2 seconds
- [ ] Location fetches in under 5 seconds
- [ ] Map loads with 3+ hospital pins
- [ ] SMS sent successfully to test contact
- [ ] Chatbot: all 8 questions flow, back button works
- [ ] Severity result shows correct color + steps
- [ ] Offline: WiFi off → SOS → SMS still sends
- [ ] Contacts: add, display, test alert, delete
- [ ] First aid library: opens offline, language toggle works
- [ ] No crashes on back button during chatbot
- [ ] Location permission denied → graceful fallback (no crash)

### Edge Cases
- [ ] No internet + no GPS → manual SMS fallback
- [ ] 4th contact blocked with error message
- [ ] Firebase unavailable → app still works offline
- [ ] Low battery → no impact on SMS sending

---

## 9. Deployment Guide

### Debug APK (For Demo Day)
```bash
cd roadsos
flutter build apk --debug

# Output location:
# build/app/outputs/flutter-apk/app-debug.apk

# Install via ADB (USB connected):
adb install build/app/outputs/flutter-apk/app-debug.apk
```

### Release APK (For Submission)
```bash
# Step 1: Create keystore (one-time setup)
keytool -genkey -v \
  -keystore ~/roadsos-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias roadsos

# Step 2: Add signing config to android/app/build.gradle
# (see Flutter docs for signing config block)

# Step 3: Build release APK
flutter build apk --release

# Output:
# build/app/outputs/flutter-apk/app-release.apk
```

### Demo Phone Setup
```bash
# 1. Full charge (100%)
# 2. Enable Stay Awake in Developer Options
# 3. Brightness: maximum
# 4. WiFi: connected (for map demo)
# 5. Do Not Disturb: ON (except contacts)
# 6. Pre-add 1 test contact in the app
# 7. Send test SMS to yourself before demo
# 8. Have screen recording on backup device
```

### Screen Recording Backup
```bash
# Record via ADB
adb shell screenrecord --time-limit 120 /sdcard/roadsos_demo.mp4

# Pull to computer
adb pull /sdcard/roadsos_demo.mp4 ./demo_backup.mp4
```

### Post-Hackathon: Google Play Store
```bash
# Build App Bundle
flutter build appbundle --release

# Upload app-release.aab to:
# play.google.com/console → Create app → Production → Upload
```

---

## 10. Edge Cases & Solutions

| Edge Case | Problem | Our Solution |
|-----------|---------|-------------|
| No Internet | Maps won't load | SMS-only mode auto-activates |
| No GPS | No coordinates | Ask for landmark; SMS with note |
| GPS Inaccurate | Wrong location | Show accuracy radius; allow manual pin drag |
| Wrong Severity | Under-classification | Default bias to CRITICAL; always show 108 |
| Contacts Unreachable | SMS unread | 3 contacts simultaneous + WhatsApp |
| Location Denied | No permission | Graceful fallback; offline SMS |
| Firebase Down | Incident not saved | Local-first; sync when back online |
| Maps Rate Limited | API quota | Cache results; fallback to Google Maps app |

---

*RoadSoS — IIT Madras Hackathon 2026 | v1.0.0*
