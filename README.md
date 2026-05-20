# Kisan AI Flutter Platform

Enterprise Flutter agri-intelligence app for Indian farmers. The app is WhatsApp-first, Supabase-backed, multilingual, offline-aware, and prepared for AI advisory, geospatial farm intelligence, satellite analytics, yield intelligence, and push notifications.

## Current Implementation

- Clean feature-first structure under `lib/core`, `lib/shared`, `lib/features`, and `lib/routes`.
- Riverpod-only state management with `AsyncNotifier`, repository providers, and composed feature providers.
- Supabase OTP auth, profile, farms, advisories, weather snapshots, satellite insights, notifications, chat messages, storage, realtime, and RLS schema.
- Google Maps farm polygon editor with draggable points and acreage calculation.
- Hive cache service for offline dashboard/farm/advisory/chat fallback.
- Dio API client with auth injection, retry, logging, timeouts, and error mapping.
- Firebase FCM and local notification bootstrap.
- Easy Localization with English, Hindi, and Marathi translation files.
- Material 3 light/dark theme, reusable cards/buttons/async states, responsive screens.

## Required Local Files

Create or update `.env`:

```env
APP_ENV=development
SUPABASE_URL=https://pezmxujnnwarhbgvutal.supabase.co
SUPABASE_ANON_KEY=<your-supabase-anon-key>
GOOGLE_MAPS_API_KEY=<your-google-maps-api-key>
ADVISORY_API_BASE_URL=https://api.example.com/advisory
WEATHER_API_BASE_URL=https://api.example.com/weather
SATELLITE_API_BASE_URL=https://api.example.com/satellite
```

Add Firebase Android config:

```text
android/app/google-services.json
```

Add the Maps key to Android Gradle:

```properties
# android/local.properties
GOOGLE_MAPS_API_KEY=<your-google-maps-api-key>
```

In development, missing service keys are shown in the UI instead of leaving the app on a blank startup screen. OTP login still requires a real `SUPABASE_ANON_KEY`, and the farm map requires `GOOGLE_MAPS_API_KEY`.

## Supabase CLI

This repo is initialized with Supabase CLI and project ref:

```text
pezmxujnnwarhbgvutal
```

Link and push the schema after logging in and obtaining the remote DB password:

```powershell
npx --yes supabase@latest login
npx --yes supabase@latest link --project-ref pezmxujnnwarhbgvutal --password <remote-db-password>
npx --yes supabase@latest db push
```

The initial migration is:

```text
supabase/migrations/20260520095110_enterprise_agri_schema.sql
```

It creates farmer profiles, farms, advisories, weather snapshots, satellite insights, notifications, chat history, sync queue, storage bucket policy, RLS policies, and realtime publications.

## Development Commands

```powershell
flutter pub get
flutter analyze
flutter test
dart run build_runner build --delete-conflicting-outputs
```

## Production Notes

- Enable Supabase phone auth with a production SMS provider before OTP login is used by real farmers.
- Configure Firebase Cloud Messaging and notification permissions for Android 13+.
- Restrict Supabase RLS policies further for staff/admin service roles before adding back-office workflows.
- Store service-role keys only in secure backend systems, never in Flutter.
- Replace placeholder advisory/weather/satellite endpoints with backend APIs or edge functions.
- Use app signing, obfuscation, crash reporting, and release monitoring before Play Store distribution.
