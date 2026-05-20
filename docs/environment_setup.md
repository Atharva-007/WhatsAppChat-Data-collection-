# Environment Setup

1. Install Flutter stable and confirm:

```powershell
flutter --version
dart --version
```

2. Install dependencies:

```powershell
flutter pub get
```

3. Configure `.env` from `.env.example`.

4. Add Firebase:

```text
android/app/google-services.json
```

5. Configure Google Maps:

- Enable Maps SDK for Android in Google Cloud.
- Add the key to `.env`.
- Add the same key to `android/local.properties`:

```properties
GOOGLE_MAPS_API_KEY=<key>
```

6. Configure Supabase:

```powershell
npx --yes supabase@latest login
npx --yes supabase@latest link --project-ref pezmxujnnwarhbgvutal --password <remote-db-password>
npx --yes supabase@latest db push
```

7. In Supabase Dashboard, open Authentication > Providers > Phone. Enable Phone provider and configure an SMS provider before testing OTP login. If this is not configured, Supabase returns `400 Unsupported phone provider`.

## Local Supabase OTP Test

For local development without sending SMS, start Supabase with Studio excluded:

```powershell
$env:SUPABASE_AUTH_SMS_TWILIO_AUTH_TOKEN='local-dev-token'
npx --yes supabase@latest start -x studio
```

The local `.env` should use:

```env
SUPABASE_URL=http://127.0.0.1:54321
SUPABASE_ANON_KEY=sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH
```

Use this fixed OTP in the app:

```text
Phone: 9876543210
OTP: 123456
```
