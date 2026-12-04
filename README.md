# Memory Cards: Kids

A colorful memory-match game for children — stages, themes, coins, sounds, and AdMob (test units by default).

## Requirements

- Flutter **3.50+** / Dart **3.14+**
- Android Studio / Xcode for device builds

## Setup

```bash
git clone https://github.com/karavyasolutions/MemoryCards.git
cd MemoryCards
flutter pub get
```

### AdMob

The app ships with Google’s **official sample** ad unit IDs (`AdConfig.useTestAds == true` and matching Android manifest placeholders), so ads fill in debug and release while testing.

When you are ready for production:

1. Put your real IDs in root `.env` (keys match `.env.example`). Prefer keeping live IDs only on your machine — do not push production secrets.
2. Set `AdConfig.useTestAds` to `kDebugMode` in `lib/services/ad_config.dart`.
3. In `android/app/build.gradle.kts`, wire release `manifestPlaceholders["admobAppId"]` back to the value from `.env`.

## Run

```bash
flutter run
# or
flutter run --release
```

## Test & analyze

```bash
flutter analyze
flutter test
```

## Build Android APK

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```

Release APKs and the `releases/` folder are intentionally **not** committed.

## Project layout

```
lib/
  data/       # levels, stages, themes
  models/
  screens/    # splash, home, gameplay, settings, …
  services/   # storage, ads, sound
  widgets/
assets/
  branding/   # launcher icon source
  sounds/
```

## License

Private / unpublished (`publish_to: 'none'`).
