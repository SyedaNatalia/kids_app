# kids_parental_control

A new Flutter project.

## Getting Started
# 🛡️ KidGuard — Smart Kids App with Parental Controls
### Flutter Project — Full Documentation

---

## 📁 Project Structure

```
kidguard_app/
├── lib/
│   ├── main.dart                        ← App entry point
│   ├── theme/
│   │   └── app_theme.dart               ← Colors, fonts, gradients
│   ├── models/
│   │   └── models.dart                  ← ChildModel, UsageReport, GpsLocation, ContentItem
│   ├── services/
│   │   ├── content_filter_service.dart  ← Blocks illegal/adult content
│   │   ├── screen_time_service.dart     ← Timer + WiFi disable on timeout
│   │   └── gps_tracker_service.dart     ← Live GPS + geofencing
│   ├── screens/
│   │   ├── splash/
│   │   │   └── splash_screen.dart       ← Animated splash screen
│   │   ├── child/
│   │   │   └── kids_dashboard.dart      ← Age-appropriate kids UI
│   │   ├── parent/
│   │   │   └── parent_dashboard.dart    ← Full parent control center
│   │   ├── onboarding/                  ← (TODO) Setup wizard
│   │   └── auth/                        ← (TODO) PIN / biometric
│   ├── widgets/                         ← (TODO) Shared reusable widgets
│   ├── providers/                       ← (TODO) Riverpod state providers
│   └── utils/                           ← (TODO) Helpers, constants
├── assets/
│   ├── images/                          ← Background images (add here)
│   ├── animations/                      ← Lottie JSON files (add here)
│   └── fonts/                           ← Nunito font files (add here)
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml          ← Add permissions (see below)
├── pubspec.yaml                         ← ALL packages listed here
└── README.md                            ← This file
```

---

## 📦 Key Packages & Their Purpose

### State Management
| Package | Purpose |
|---|---|
| `flutter_riverpod` | Global state management |
| `riverpod_annotation` | Code generation for providers |

### Firebase (Backend)
| Package | Purpose |
|---|---|
| `firebase_core` | Firebase initialization |
| `firebase_auth` | Parent account login |
| `cloud_firestore` | Store child profiles, reports, locations |
| `firebase_storage` | Store child avatars, content thumbnails |
| `firebase_analytics` | Track app usage |
| `firebase_messaging` | Push notifications to parents |
| `cloud_functions` | Scheduled tasks (midnight reset, alerts) |

### GPS & Location
| Package | Purpose |
|---|---|
| `geolocator` | Get device GPS coordinates |
| `google_maps_flutter` | Show map in parent dashboard |
| `background_locator_2` | Track location even when app is closed |
| `flutter_background_service` | Keep GPS running in background |

### Screen Time & Control
| Package | Purpose |
|---|---|
| `app_usage` | Read how long apps were used |
| `flutter_foreground_task` | Keep timer running when app minimized |
| `workmanager` | Schedule background jobs (midnight reset) |
| `wifi_iot` | Disable WiFi on Android when time runs out |
| `connectivity_plus` | Detect network status |
| `flutter_local_notifications` | Show timer warnings to child/parent |

### Security & Auth
| Package | Purpose |
|---|---|
| `local_auth` | Fingerprint / Face ID for parent mode |
| `pin_code_fields` | Parent PIN entry screen |
| `flutter_secure_storage` | Store PIN & blocked keywords safely |
| `crypto` | Hash PIN securely |

### Content Safety
| Package | Purpose |
|---|---|
| `flutter_inappwebview` | In-app browser with URL filtering |
| `webview_flutter` | Embed web content safely |

### UI & Animations
| Package | Purpose |
|---|---|
| `lottie` | JSON animations (stars, rockets, etc.) |
| `rive` | Interactive character animations |
| `flutter_animate` | Easy entry/exit animations |
| `animated_text_kit` | Typewriter, wave text effects |
| `shimmer` | Loading placeholders |
| `google_fonts` | Nunito font (kid-friendly) |
| `glassmorphism` | Frosted glass effect cards |
| `fl_chart` | Bar charts, pie charts for reports |
| `confetti` | Star/confetti reward animations |

### Media
| Package | Purpose |
|---|---|
| `video_player` + `chewie` | Play educational videos |
| `youtube_player_flutter` | Embed curated YouTube content |
| `audioplayers` | Play sound effects & reward sounds |

---

## 🔑 Android Permissions (AndroidManifest.xml)

```xml
<!-- Location -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>

<!-- WiFi Control -->
<uses-permission android:name="android.permission.CHANGE_WIFI_STATE"/>
<uses-permission android:name="android.permission.ACCESS_WIFI_STATE"/>
<uses-permission android:name="android.permission.CHANGE_NETWORK_STATE"/>

<!-- Notifications -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.VIBRATE"/>

<!-- Background -->
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>

<!-- Biometric -->
<uses-permission android:name="android.permission.USE_BIOMETRIC"/>
<uses-permission android:name="android.permission.USE_FINGERPRINT"/>

<!-- Storage -->
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.INTERNET"/>
```

---

## 🔧 Setup Steps

### 1. Install Flutter
```
https://flutter.dev/docs/get-started/install
Flutter version: 3.19+, Dart 3.0+
```

### 2. Clone & Install packages
```bash
cd kidguard_app
flutter pub get
```

### 3. Firebase Setup
- Go to https://console.firebase.google.com
- Create project "KidGuard"
- Add Android app (package: com.kidguard.app)
- Download `google-services.json` → place in `android/app/`
- Add iOS app → download `GoogleService-Info.plist` → place in `ios/Runner/`

### 4. Google Maps
- Get API key from https://console.cloud.google.com
- Enable: Maps SDK for Android/iOS, Geocoding API
- Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data android:name="com.google.android.geo.API_KEY"
           android:value="YOUR_API_KEY"/>
```

### 5. Fonts (Nunito)
- Download from https://fonts.google.com/specimen/Nunito
- Place .ttf files in `assets/fonts/`

### 6. Run the app
```bash
flutter run
```

---

## 🚀 Features Summary

| Feature | Status | Notes |
|---|---|---|
| 3 Age Levels (2-5, 6-9, 10-13) | ✅ Ready | Models + UI complete |
| Kids Dashboard | ✅ Ready | Animated, colorful cards |
| Parent Dashboard | ✅ Ready | Tabs: Overview, Timer, GPS, Reports, Controls |
| Content Filter | ✅ Ready | Master blocklist + level-specific + parent custom |
| Screen Time Timer | ✅ Ready | Foreground service, warnings, WiFi disable |
| WiFi Auto-Disable | ✅ Ready | `wifi_iot` — Android only |
| GPS Tracking | ✅ Ready | Background location + Firestore history |
| Geofencing Alerts | ✅ Ready | Alert if child leaves safe zone |
| Parent PIN Lock | 🔧 TODO | Use `pin_code_fields` + `local_auth` |
| Onboarding Flow | 🔧 TODO | First-time setup screens |
| Reward System | 🔧 TODO | Stars + confetti + bonus time |
| Bedtime Auto-Lock | 🔧 TODO | WorkManager scheduled task |
| Content Library | 🔧 TODO | Firebase-hosted curated content |
| Urdu Language | 🔧 TODO | i18n with `AppStrings` map |

---

## 💡 Scalability Notes

- **Multi-child**: Supports unlimited child profiles
- **Multi-language**: Urdu + English ready via `AppStrings`
- **Content**: Add via Firebase — no app update needed
- **Subscription**: Add `purchases_flutter` (RevenueCat) for Free/Premium
- **Tablet**: Responsive layout with `LayoutBuilder`

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
