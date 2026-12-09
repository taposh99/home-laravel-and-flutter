# Lumen 11 + Flutter — Signup / Login / Hello World

## Backend (`backend/`, Lumen 11.2, PHP 8.4)

1. Laragon এ MySQL চালু করুন (database `flutter_auth` আগেই বানানো আছে)।
2. Server চালান:
   ```bash
   cd backend
   php -S 0.0.0.0:8000 -t public
   ```

| Method | URL | Auth | Body |
|---|---|---|---|
| POST | `/api/register` | — | `name, email, password, password_confirmation` |
| POST | `/api/login` | — | `email, password` → `{ token }` |
| GET | `/api/hello` | `Authorization: Bearer <token>` | → `{ message: "Hello World", user }` |
| POST | `/api/logout` | `Authorization: Bearer <token>` | — |

## Flutter (`mobile/`)

1. Flutter SDK + Android Studio install করুন, `flutter doctor` এ সব ✓ করুন।
2. Platform folder বানান (`lib/` এর code overwrite হবে না):
   ```bash
   cd mobile
   flutter create . --project-name mobile --platforms android
   flutter pub get
   ```
3. `android/app/src/main/AndroidManifest.xml` এ `<application` tag এ যোগ করুন:
   ```xml
   android:usesCleartextTraffic="true"
   ```
   (local `http://` server এ কথা বলার জন্য দরকার)
4. চালান:
   - Android emulator: `flutter run`  (default URL `http://10.0.2.2:8000`)
   - আসল phone (একই WiFi): `flutter run --dart-define=API_URL=http://<PC-এর-IP>:8000`
     — Windows Firewall এ port 8000 allow করতে হতে পারে।

Flow: Sign up → Login → "Hello World" → Logout
