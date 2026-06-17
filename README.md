# Menu Optimizer

Menu Optimizer is a dark-mode Flutter Android app for fast hospitality menu
costing. Phase 1 supports Supabase authentication, camera OCR, AI-assisted menu
parsing, dish review, ingredient assignment, costing, analytics, and Hive
offline cache.

## Architecture

- `lib/models`: strongly typed domain records
- `lib/services`: Supabase, OCR, AI gateway, local storage, and future
  integration boundaries
- `lib/providers`: UI-independent state and workflow coordination
- `lib/screens`: task-focused screens
- `lib/widgets`: reusable operational UI
- `lib/utils`: validation, formatting, errors, and pure costing calculations
- `supabase/schema.sql`: PostgreSQL tables, triggers, indexes, and RLS
- `supabase/functions/parse-menu`: authenticated OpenAI gateway

The OpenAI key is never shipped in the Android app. The client invokes the
authenticated Supabase Edge Function instead.

## Flutter Installation

1. Install the current stable Flutter SDK from
   `https://docs.flutter.dev/get-started/install/windows/mobile`.
2. Add Flutter's `bin` directory to `PATH`.
3. Install Android Studio, Android SDK Platform 35 or newer, and an emulator.
4. Run:

```powershell
flutter doctor
flutter pub get
```

The Android host, Gradle wrapper, camera permission, and launcher resources are
already included in the project.

## Supabase Setup

1. Create a Supabase project.
2. Open SQL Editor and run `supabase/schema.sql`.
3. In Authentication, enable Email provider. Create staff accounts in the
   Supabase dashboard; self-registration is intentionally omitted for an
   internal operations tool.
4. Install and authenticate the Supabase CLI.
5. Set and deploy the OpenAI-backed Edge Function:

```powershell
supabase secrets set OPENAI_API_KEY=your-openai-api-key
supabase functions deploy parse-menu
```

6. Copy `config.example.json` to `config.local.json` and replace the Supabase
   URL and publishable anon key.

## Run And Verify

```powershell
flutter pub get
flutter analyze
flutter test
flutter run --dart-define-from-file=config.local.json
```

Supabase Flutter persists the authenticated session securely. Hive keeps the
last loaded dishes, ingredient assignments, and temporary OCR text available
for offline viewing.

## Android Deployment

Create a release signing key before production distribution:

```powershell
keytool -genkeypair -v -keystore menu-optimizer-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Create `android/key.properties` with these values:

```properties
storePassword=your-store-password
keyPassword=your-key-password
keyAlias=upload
storeFile=C:/absolute/path/to/menu-optimizer-upload.jks
```

The keystore and `key.properties` are ignored by Git. Protect and back up the
keystore; it is required for every production update.

Build an APK for controlled device installation:

```powershell
flutter build apk --release --dart-define-from-file=config.local.json
```

Build an Android App Bundle for managed Play distribution:

```powershell
flutter build appbundle --release --dart-define-from-file=config.local.json
```

Run the release build on representative kitchen devices and verify camera
permission, OCR in typical lighting, offline cache access, and session expiry.

## Costing Rules

Ingredient cost is `(pack cost / pack size) * quantity used`. Pack size and
quantity used must use the same unit. Dish gross profit is selling price minus
ingredient cost. Food cost percentage is dish cost divided by selling price.

## Future Integrations

`OperationsIntegration` defines a protocol-neutral boundary for later
telemetry, inventory, MQTT, edge device, and portion tracking adapters. Phase 1
does not connect to or simulate those systems.
