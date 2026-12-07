# Memory Cards: Kids

A colorful memory-match game for children — stages, themes, coins, sounds, and AdMob.

## Requirements

- Flutter **3.50+** / Dart **3.14+**
- Android Studio / Xcode for device builds
- Firebase project (for live ad unit IDs via Remote Config)

## Setup

```bash
git clone https://github.com/karavyasolutions/MemoryCards.git
cd MemoryCards
flutter pub get
```

### AdMob via Firebase (no `.env`)

| Build | Ads used |
|-------|----------|
| Debug (`flutter run`) | Google **sample** units |
| Release | **Firebase Remote Config** unit IDs (baked-in live fallbacks if offline) |

**Unit IDs** (banner / rewarded / interstitial) → Firebase Remote Config  
**App ID** (`…~…`) → Android manifest / iOS Info.plist (cannot be Remote Config)

Follow **[docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md)**:

1. Add Android app `com.karavyasolutions.memorycards` in Firebase  
2. Put `google-services.json` in `android/app/`  
3. Publish Remote Config keys: `admob_banner_unit_id`, `admob_rewarded_unit_id`, `admob_interstitial_unit_id`

## Google Play Store

Play Console does **not** use env vars. Build a signed AAB with live App ID + Firebase wired, then upload.

### Checklist

1. **Package** — `applicationId` is `com.karavyasolutions.memorycards` (match AdMob + Firebase + Play)
2. **Firebase** — `google-services.json` + Remote Config published ([setup](docs/FIREBASE_SETUP.md))
3. **Upload keystore**

   ```bash
   keytool -genkey -v -keystore android/upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   cp android/key.properties.example android/key.properties
   # edit passwords + storeFile
   ```

4. **Build**

   ```bash
   flutter build appbundle --release
   # build/app/outputs/bundle/release/app-release.aab
   ```

5. **Play Console** — upload AAB, store listing, Ads = Yes, privacy policy:
   `https://karavyasolutions.github.io/MemoryCards/privacy-policy.html`

### Privacy policy

Source: `docs/privacy-policy.html`  
Public URL (after GitHub Pages):  
**https://karavyasolutions.github.io/MemoryCards/privacy-policy.html**

## Run / test

```bash
flutter run
flutter test
flutter build appbundle --release
```

## Project layout

```
lib/
  data/
  models/
  screens/
  services/   # storage, ads, Firebase Remote Config, sound
  widgets/
docs/
  privacy-policy.html
  FIREBASE_SETUP.md
assets/
```

## License

Private / unpublished (`publish_to: 'none'`).
