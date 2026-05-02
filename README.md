# Clearance Deals Canada

Flutter app for browsing Canadian clearance deals by retailer, nearby store, category, discount, and product search.

This app uses public website endpoints discovered from ClearanceCheck. It caches store lists locally and caches deal results per retailer/store for at least 5 minutes.

## Features

- Retailer selection with last retailer remembered
- GPS location lookup, manual store/city search, radius filters, and distance sorting
- Store list with pull-to-refresh
- Deal list with image, title, category, prices, discount, stock, aisle, sizes, search, filters, and sorting
- Product links open in the external browser
- Local persistent favorites
- Settings for cache clearing, dark mode, disclaimer, and app version

## Setup

Install Flutter stable, then run:

```bash
flutter pub get
flutter create --platforms=android,ios --org com.clearancedeals.canada .
flutter test
```

After platform files are generated, ensure Android and iOS location permission strings are present if Flutter did not merge them automatically:

- Android: `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION`
- iOS: `NSLocationWhenInUseUsageDescription`

## Build APK Locally

```bash
flutter pub get
flutter test
flutter build apk --debug
```

Debug APK output:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

## GitHub Actions APK Build

The workflow at `.github/workflows/android-build.yml` checks out the repo, sets up Flutter stable, runs `flutter pub get`, runs tests, builds a debug APK, and uploads it as an artifact named `clearance-deals-canada-debug-apk`.

## Disclaimer

Prices and inventory are estimates. Call the store before travelling.

This is an unofficial app using unofficial public endpoints. TODO: replace this integration with an official API or written permission if one becomes available.
