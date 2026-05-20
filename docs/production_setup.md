# Production Setup

## Supabase

- Apply migrations with Supabase CLI.
- Enable RLS on all farmer-owned tables.
- Configure phone auth, SMS templates, and rate limits.
- Create separate service-role backend jobs for advisory generation, weather ingestion, and satellite ingestion.
- Keep service-role keys out of the Flutter app.

## Firebase

- Register Android app ID `com.agritech.kisanai`.
- Add `google-services.json`.
- Configure FCM topics such as `weather_alerts`, `advisory_updates`, and `satellite_health`.
- Test foreground, background, and terminated notification flows.

## Google Maps

- Restrict the API key to Android package `com.agritech.kisanai` and the release SHA fingerprints.
- Enable Maps SDK for Android.

## Flutter Release

```powershell
flutter analyze
flutter test
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

Use Play App Signing, versioned releases, crash reporting, and staged rollout for farmer cohorts.
