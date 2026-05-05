# InspireQuotes

Modern quotes app with Canva-like cards, Firebase Google Sign-In, AdMob, Bloc, Repository pattern, Clean Architecture, and GoRouter.

## Setup

1) Dependencies
- flutter pub get
- For iOS: cd ios && pod install

2) Firebase files
- Android: place `android/app/google-services.json`
- iOS: place `ios/Runner/GoogleService-Info.plist`
- iOS Info.plist: replace `REVERSED_CLIENT_ID` with the value from `GoogleService-Info.plist`

3) Platform notes
- Android permissions: INTERNET, ACCESS_NETWORK_STATE, READ_MEDIA_IMAGES (Android 13+), legacy WRITE_EXTERNAL_STORAGE (maxSdk 28)
- iOS Photos usage string added for saving images

4) Run
- flutter run

## Screenshots
- Place screenshots in `docs/screenshots/`

## Features
- Quotes infinite scroll (Dio + Bloc)
- Canva-like card designs with gradients, BlurHash, Google Fonts
- Download/share images (RepaintBoundary capture)
- Firebase Auth (Google Sign-In) with Profile screen
- AdMob banner and interstitial (test units)
- GoRouter navigation and theme toggle (light/dark)
