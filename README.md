# Memory Cards: Kids

A colorful memory-match game for children — stages, themes, coins, sounds, and AdMob.

## Requirements

- Flutter **3.50+** / Dart **3.14+**
- Android Studio / Xcode for device builds

## Setup

```bash
git clone https://github.com/karavyasolutions/MemoryCards.git
cd MemoryCards
cp .env.example .env   # then paste your live AdMob IDs into .env
flutter pub get
```

### AdMob (local `.env`)

| Build | Ads used |
|-------|----------|
| `flutter run` (debug) | Google **sample** units (safe for testing) |
| `flutter build appbundle --release` | **Live** IDs from `.env` |

Keys in `.env`:

```env
ADMOB_APP_ID=ca-app-pub-….~….
ADMOB_REWARDED_UNIT_ID=ca-app-pub-…./….
ADMOB_BANNER_UNIT_ID=ca-app-pub-…./….
ADMOB_INTERSTITIAL_UNIT_ID=ca-app-pub-…./….
```

Get these from [AdMob Console](https://admob.google.com) → your app → Ad units.  
`.env` is gitignored — never commit live IDs.

## Google Play Store — important about “env variables”

**Play Console does not use `.env` files.** There is nowhere in Play Store to paste `ADMOB_*` variables.

What happens instead:

1. You put live IDs in the project’s root **`.env` on your machine** (or CI secrets).
2. You build a **release App Bundle** — Flutter/Gradle **bake** those IDs into the AAB.
3. You upload that AAB to Play Console.
4. In Play Console you only **declare** that the app contains ads (policy form), link AdMob if asked, and complete store listing / content rating / target audience.

### One-time Play checklist

1. **Application ID** — already set to `com.karavyasolutions.memorycards` in `android/app/build.gradle.kts`. Create the Android app in AdMob and Play Console with this **exact** package name.
2. **Upload keystore** (keep a backup forever):

   ```bash
   keytool -genkey -v -keystore android/upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   cp android/key.properties.example android/key.properties
   # edit android/key.properties with passwords + storeFile path
   ```

3. **Live `.env`** on the machine that builds the AAB (see above).
4. **Build & upload**:

   ```bash
   flutter build appbundle --release
   # output: build/app/outputs/bundle/release/app-release.aab
   ```

5. **Play Console** ([play.google.com/console](https://play.google.com/console)):
   - Create app → upload the `.aab`
   - Store listing (title, description, screenshots, icon)
   - App content: **Ads = Yes**, target age / Families if applicable
   - Privacy policy URL:
     `https://karavyasolutions.github.io/MemoryCards/privacy-policy.html`
   - Content rating questionnaire
   - Link AdMob / Payments if prompted under Monetization setup

### Privacy policy

Public page (GitHub Pages):  
**https://karavyasolutions.github.io/MemoryCards/privacy-policy.html**

Source file: `docs/privacy-policy.html`. Update the contact email in that file if `privacy@karavyasolutions.com` is not your real inbox.

### What you configure where

| Value | Where |
|-------|--------|
| AdMob App ID + ad unit IDs | Local `.env` → baked into AAB at build time |
| Android App ID (package name) | `android/app/build.gradle.kts` → `applicationId` |
| Signing passwords / keystore | `android/key.properties` (gitignored) |
| “Contains ads”, age, privacy | Play Console forms (not env vars) |
| AdMob ↔ Play link | AdMob + Play Console monetization settings |

## Run / test

```bash
flutter run                          # debug = sample ads
flutter build appbundle --release    # Play upload binary
flutter test
```

## Project layout

```
lib/
  data/       # levels, stages, themes
  models/
  screens/
  services/   # storage, ads, sound
  widgets/
assets/
  branding/
  sounds/
```

## License

Private / unpublished (`publish_to: 'none'`).
