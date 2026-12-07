# Firebase Remote Config — AdMob unit IDs

Ad **unit** IDs (banner / rewarded / interstitial) load from Firebase Remote Config.  
The AdMob **App ID** (`ca-app-pub-…~…`) stays in native Android/iOS config (required before startup).

## 1. Create Firebase project

1. Open [Firebase Console](https://console.firebase.google.com/)
2. Add project (or use an existing one)
3. Add an **Android** app with package name: `com.karavyasolutions.memorycards`
4. Download **`google-services.json`**
5. Place it at: `android/app/google-services.json`

(Optional iOS later: add iOS app + `ios/Runner/GoogleService-Info.plist`)

## 2. Remote Config parameters

In Firebase → **Remote Config** → create these **String** keys:

| Parameter key | Example value |
|---------------|---------------|
| `admob_rewarded_unit_id` | `ca-app-pub-7687233197856980/4873193237` |
| `admob_banner_unit_id` | `ca-app-pub-7687233197856980/7786684078` |
| `admob_interstitial_unit_id` | `ca-app-pub-7687233197856980/3775733987` |

Publish the config.

## 3. Run the app

```bash
flutter pub get
flutter run          # debug → Google sample ad units
flutter run --release  # live units from Remote Config (or baked-in fallbacks)
```

If `google-services.json` is missing, the app still starts and uses baked-in live fallbacks in release; Firebase is simply skipped.

## 4. Change IDs later

Update the values in Firebase Remote Config and publish — no new app store build required for unit ID changes (clients pick them up on next fetch, usually within an hour in release).
