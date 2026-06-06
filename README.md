# World Direction Compass

A production-grade Flutter Android application that acts as a real-world directional compass pointing toward **any location on Earth**. Unlike a standard compass that only indicates north, this app:

- Accepts a search query for any city, landmark, or address
- Calculates the true great-circle bearing from the user's live GPS position to the target
- Reads the device's fused heading (magnetometer + accelerometer) in real time
- Rotates the on-screen arrow so it always points toward the destination as the user physically turns

---

## Architecture Overview

```
lib/
├── core/
│   ├── config/          ← AppConfig (API keys), AppTheme, AppColors
│   ├── constants/       ← Tunable knobs (filter alpha, thresholds, cache keys)
│   ├── errors/          ← Typed AppException hierarchy + Failure value object
│   └── utils/
│       ├── angle_utils.dart         ← Pure angle maths (normalize, lerp, cardinal)
│       ├── bearing_calculator.dart  ← Haversine bearing + distance + formatting
│       ├── sensor_filter.dart       ← Angular LPF, adaptive filter, motion detector
│       └── location_utils.dart      ← Coord formatting + declination model
│
├── domain/
│   ├── entities/        ← GeoLocation, Destination, PlaceSuggestion, CompassData
│   ├── repositories/    ← Abstract interfaces (compass, location, places)
│   └── usecases/        ← Pure business logic actions
│
├── data/
│   ├── datasources/
│   │   ├── local/       ← CacheDataSource (SharedPreferences)
│   │   └── remote/      ← PlacesDataSource (Google Places + Geocoding via dio)
│   ├── models/          ← JSON → entity adapters
│   └── repositories/    ← Concrete implementations injected via Riverpod
│
├── services/
│   ├── sensor_service.dart    ← flutter_compass + gyroscope fusion
│   ├── location_service.dart  ← geolocator wrapper with typed error handling
│   └── haptic_service.dart    ← vibration + HapticFeedback
│
├── presentation/
│   ├── providers/             ← Riverpod StateNotifiers (MVVM view-models)
│   │   ├── compass_provider.dart  ← Central engine: fuses heading + GPS + bearing
│   │   ├── location_provider.dart ← GPS stream provider
│   │   ├── search_provider.dart   ← Autocomplete with debounce + geo-bias
│   │   └── favorites_provider.dart
│   ├── screens/
│   │   ├── home/              ← Main compass screen + widgets
│   │   ├── onboarding/        ← 3-page animated intro
│   │   ├── favorites/         ← Saved & recent destinations
│   │   └── map/               ← Google Maps with marker + polyline
│   └── widgets/common/        ← GlassContainer, AnimatedGradientBorder, GlowingCircle
│
└── router/
    └── app_router.dart        ← go_router declarative routing
```

---

## Mathematical Explanation — Bearing Calculations

### 1. Forward Azimuth (Initial Bearing)

The formula derives the angle measured clockwise from true north at the *start* point of the great-circle arc:

```
θ = atan2(
      sin(Δλ) · cos(φ₂),
      cos(φ₁) · sin(φ₂) − sin(φ₁) · cos(φ₂) · cos(Δλ)
    )
```

Where:
- `φ₁, φ₂` — latitudes of origin and destination (radians)
- `Δλ` — longitude difference (radians), **normalised to (−180°, 180°]** before conversion so the formula works correctly across the International Date Line

Result is normalised to `[0°, 360°)` using `(θ + 360°) mod 360°`.

**Edge cases handled:**
- **Date Line**: normalising `Δλ` to `(−180°, 180°]` means going from −170° to +170° gives Δλ = −20° instead of +340°.
- **Poles**: `atan2` is defined for all inputs including `(0, 0)`, yielding 0° — an arbitrary but non-crashing result at the exact poles.
- **Same point**: distance is 0, bearing is 0 — harmless, arrow hidden.

### 2. Haversine Distance

```
a = sin²(Δφ/2) + cos(φ₁)·cos(φ₂)·sin²(Δλ/2)
c = 2·atan2(√a, √(1−a))
d = R·c          (R = 6 371 008.8 m, WGS-84 authalic radius)
```

Haversine is numerically stable for both short and antipodal distances.

### 3. Relative On-Screen Direction

```
relativeDirection = (targetBearing − trueHeading + 360°) mod 360°
```

This is the angle the arrow must be rotated from "pointing up" (12 o'clock) on screen. When `relativeDirection == 0°` the user is facing the destination directly.

### 4. Magnetic Declination Correction

The device magnetometer reports *magnetic* north. Geographic bearing uses *true* north. To align them:

```
trueHeading = magneticHeading + declination   (east-positive convention)
```

The app computes an on-device tilted-dipole approximation of the WMM declination: accurate to ±3° for most of the world, which is well within typical handset sensor error margins.

### 5. Sensor Smoothing

Raw magnetometer heading is noisy. The **Adaptive Angular Low-Pass Filter** applies an exponential moving average along the *shortest arc*:

```
delta   = shortestDelta(current, newSample)   ← in (−180°, 180°]
alpha   = minAlpha + (maxAlpha − minAlpha) · clamp(|delta| / fastDeltaDeg, 0, 1)
current = (current + alpha · delta + 360°) mod 360°
```

- When the device is still: `alpha ≈ 0.05` → heavy damping, eliminates jitter.
- When rotating fast: `alpha → 0.45` → needle keeps pace with the turn.
- Moving along the **shortest arc** prevents the 359°→1° wrap-around jump.

---

## Setup Instructions

### 1. Prerequisites

| Tool | Version |
|------|---------|
| Flutter | ≥ 3.19 |
| Dart | ≥ 3.3 |
| Android SDK | API 34 |
| Java / JDK | 17 |
| Google Cloud account | — |

### 2. Clone & Install Dependencies

```bash
git clone <repo-url>
cd world_direction_compass
flutter pub get
```

### 3. Google API Key Setup

You need **one** Google Cloud API key with these APIs enabled in [Google Cloud Console](https://console.cloud.google.com/):

| API | Used for |
|-----|---------|
| Places API | Autocomplete suggestions |
| Places Details API | Resolving place → coordinates |
| Geocoding API | Fallback text → coordinates |
| Maps SDK for Android | Embedded mini-map screen |

**Place the key in two locations:**

#### A. `android/app/src/main/AndroidManifest.xml`
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_ACTUAL_KEY"/>
```

#### B. Pass at build time (recommended — keeps key out of source control)
```bash
flutter run --dart-define=GOOGLE_API_KEY=YOUR_ACTUAL_KEY
# or for release APK:
flutter build apk --dart-define=GOOGLE_API_KEY=YOUR_ACTUAL_KEY
```

Without a valid key the search bar shows a warning and live search is disabled, but the compass + GPS + offline destinations continue to work.

### 4. Run on Device / Emulator

```bash
# Connect a physical device (strongly recommended — emulators have no real sensors)
flutter run
```

For best results use a **physical Android device** — emulators cannot simulate the magnetometer or real GPS.

### 5. Production APK Build

```bash
# Debug APK (for testing)
flutter build apk --debug --dart-define=GOOGLE_API_KEY=YOUR_KEY

# Release APK (signed with debug keystore — replace for Play Store)
flutter build apk --release --dart-define=GOOGLE_API_KEY=YOUR_KEY

# Split APKs by ABI (smaller download size)
flutter build apk --release --split-per-abi --dart-define=GOOGLE_API_KEY=YOUR_KEY
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

For Play Store publishing, create a keystore and configure it in
`android/key.properties` + `android/app/build.gradle` (see [Flutter deployment docs](https://docs.flutter.dev/deployment/android)).

### 6. Running Tests

```bash
flutter test
```

Core bearing maths (`BearingCalculator`, `AngleUtils`) are fully unit-tested in `test/bearing_calculator_test.dart` and run without device/emulator.

---

## Package Rationale

| Package | Why used |
|---------|---------|
| `flutter_compass` | Platform-fused (magnetometer + accelerometer) heading with tilt compensation — avoids reimplementing the AHRS filter in Dart |
| `sensors_plus` | Raw gyroscope stream for the adaptive filter's angular-speed gate |
| `geolocator` | Best-in-class GPS plugin: permission flow, continuous stream, last-known fallback |
| `permission_handler` | Unified runtime permission requests + "open Settings" deep-link |
| `dio` | Robust HTTP client with interceptors, timeouts, and clean error types for the Places API |
| `flutter_riverpod` | Compile-safe, testable state management; `StateNotifier` view-models map cleanly to MVVM |
| `go_router` | Declarative routing with deep-link support and custom page transitions |
| `flutter_animate` | Concise, chainable animations for entrance effects and pulsing icons |
| `google_maps_flutter` | Embedded map with markers, polylines, and camera control |
| `shared_preferences` | Lightweight key-value store for favorites, recents and offline last-location |
| `vibration` | Rich haptic feedback for the "on-target" lock event |

---

## Key Design Decisions

1. **Sensor fusion via flutter_compass**: the platform (Android `TYPE_ROTATION_VECTOR` / `TYPE_GEOMAGNETIC_ROTATION_VECTOR`) already applies a Kalman-style AHRS filter. We layer an additional *adaptive* angular LPF on top for the final display smoothing only.

2. **True-north pipeline**: all bearings are computed in true-north coordinates. The magnetic heading from the sensor is corrected to true north before the subtraction `relativeDirection = targetBearing − trueHeading`. This ensures geographic accuracy everywhere.

3. **Shortest-arc lerp for the needle**: the UI ticker computes `delta = shortestDelta(current, target)` each frame and steps `current += delta × 0.18`. This gives a critically-damped spring-like feel with zero overshoot, and correctly handles the 359° ↔ 1° wrap.

4. **Lifecycle-aware sensor gating**: `WidgetsBindingObserver` pauses sensor streams when the app goes to background, resuming on foreground. This is the single biggest battery saving in a compass app.

5. **Offline-first**: the compass, heading, and bearing to a previously selected destination all work without network. Only autocomplete requires internet. Last GPS position is cached in SharedPreferences as a cold-start fallback.
