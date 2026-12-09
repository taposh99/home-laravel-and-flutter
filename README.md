# Lumen 11 + Flutter — Signup / Login / Hello World

একটা ছোট demo project:
- **Backend:** Laravel Lumen 11 (PHP 8.4) + MySQL। এটা token দিয়ে auth API দেয়।
- **App:** Flutter (Android)। এতে Sign up → Login → "Hello World" → Logout।

```
home laravel and flutter/
├── backend/   ← Lumen 11 API
└── mobile/    ← Flutter app
```

---

## ১. Environment Setup (Windows, একবারই করতে হয়)

### ক) Backend: PHP + Lumen

#### ১. Laragon
1. https://laragon.org থেকে **Laragon Full** নামিয়ে install করুন।
2. এতে Apache, MySQL আর Composer একসাথে চলে আসে।

#### ২. PHP 8.4
1. Laragon এ যান: **Menu → PHP → Version**। সেখানে `php-8.4.x` থাকলে select করুন, তাহলেই হয়ে গেল।
2. না থাকলে:
   - https://windows.php.net/download/ থেকে **PHP 8.4 → VS17 x64 Thread Safe → Zip** নামান। Laragon এর Apache এর জন্য *Thread Safe* টাই লাগে।
   - Extract করে রাখুন `D:\laragon\bin\php\php-8.4.x-Win32-vs17-x64\` এ।
   - Laragon → Menu → PHP → Version → 8.4 select করুন।
3. `php.ini` এ এই extension গুলো চালু থাকতে হবে: `openssl`, `pdo_mysql`, `mbstring`, `fileinfo`, `curl`।
4. Check করুন:
   ```bash
   php -v
   ```

#### ৩. Composer
Laragon এর সাথেই আসে। Check করুন:
```bash
composer -V
```

#### ৪. MySQL
1. Laragon এ **Start All** চাপুন।
2. **`flutter_auth`** নামে database বানান। Laragon → **Database** button (HeidiSQL) থেকে বানাতে পারেন, অথবা terminal থেকে:
   ```bash
   mysql -uroot -e "CREATE DATABASE flutter_auth CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
   ```

### খ) Flutter + Android

#### ৫. Git
https://git-scm.com থেকে install করুন। Flutter চালাতে Git লাগে।

#### ৬. VS Code + Flutter SDK
1. VS Code এ Extensions (`Ctrl+Shift+X`) খুলে **Flutter** install করুন।
2. `Ctrl+Shift+P` চেপে **`Flutter: New Project`** লিখুন, তারপর **Download SDK** এ ক্লিক করুন।
3. Location হিসেবে **`C:\`** দিন। SDK বসবে `C:\flutter` এ।
   - `C:\Program Files` বা নামে space আছে এমন folder বেছে নেবেন না।
4. "Downloading" আর "Initializing" শেষ হলে **Add SDK to PATH** এ ক্লিক করুন।
5. Project location জানতে চাইলে **Esc** চাপুন। Project আগে থেকেই আছে।
6. VS Code বন্ধ করে আবার খুলুন, তারপর check করুন:
   ```bash
   flutter --version
   ```

#### ৭. Android Studio
1. https://developer.android.com/studio থেকে নামিয়ে install করুন। **Android Virtual Device** এ টিক থাকতে হবে।
2. প্রথমবার খোলার পর:
   - Data sharing জানতে চাইলে: **Don't send**
   - Import settings: **Do not import**
   - Install Type: **Standard**
   - License: প্রতিটা item এ **Accept**, তারপর **Finish**
   - এতে Android SDK (`%LOCALAPPDATA%\Android\Sdk`), Emulator আর একটা virtual device নিজে থেকেই চলে আসবে।
3. **More Actions → SDK Manager → SDK Tools** এ গিয়ে **Android SDK Command-line Tools (latest)** এ টিক দিয়ে Apply চাপুন।
4. Emulator না থাকলে: **More Actions → Virtual Device Manager → Create** এ গিয়ে একটা Pixel বানান।

#### ৮. NDK (Gradle নিজে install করতে না পারলে)
Build এর সময় `sdkmanager did not install NDK ...` error এলে এটা চালান:
```bash
"%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat" --install ndk/28.2.13676358
```
নতুন cmdline-tools এ package এর নাম লিখতে `;` না দিয়ে `/` দিতে হয়।

#### ৯. শেষ check
```bash
flutter doctor --android-licenses
```
```bash
flutter doctor
```
**Flutter** আর **Android toolchain** এর পাশে ✓ এলেই চলবে। *Visual Studio* এর পাশে ✗ থাকলে সমস্যা নেই, ওটা শুধু Windows desktop app বানাতে লাগে।

---

## ২. Project প্রথমবার চালু করা (নতুন PC তে বা clone করার পর)

### Backend
```bash
cd backend
composer install
copy .env.example .env
```
`.env` এ এই দুটো বদলান:
- `APP_KEY=` এর পরে ৩২ অক্ষরের একটা random string দিন। বানাতে চাইলে চালান: `php -r "echo bin2hex(random_bytes(16));"`
- DB এর তথ্য ঠিক আছে কিনা দেখুন: `DB_DATABASE=flutter_auth`, `DB_USERNAME=root`, `DB_PASSWORD=`

তারপর table গুলো বানান:
```bash
php artisan migrate
```

### Flutter
```bash
cd mobile
flutter pub get
```

---

## ৩. প্রতিদিন যেভাবে চালাবেন

1. **Laragon → Start All** চাপুন (MySQL চালু হবে)।
2. **Backend চালান:**
   ```bash
   cd backend
   php -S 0.0.0.0:8000 -t public
   ```
3. **Emulator চালু করুন:** Android Studio → Device Manager → ▶।
4. **App চালান** (আরেকটা terminal এ):
   ```bash
   cd mobile
   flutter run
   ```
   Code বদলালে terminal এ **`r`** চাপুন (hot reload)। পুরো app নতুন করে চালু করতে চাইলে **`R`** চাপুন।

### আসল phone এ চালাতে চাইলে
Phone আর PC একই WiFi তে থাকতে হবে। USB debugging চালু করে cable দিয়ে লাগান, তারপর:
```bash
flutter run --dart-define=API_URL=http://<PC-এর-IP>:8000
```
- PC এর IP দেখতে `ipconfig` চালান।
- Windows Firewall এ port 8000 allow করতে হতে পারে।

---

## ৪. API

| Method | URL | Auth | Body / Response |
|---|---|---|---|
| POST | `/api/register` | — | `name, email, password, password_confirmation` → 201 |
| POST | `/api/login` | — | `email, password` → `{ token, user }` |
| GET | `/api/hello` | `Authorization: Bearer <token>` | → `{ message: "Hello World", user }` |
| POST | `/api/logout` | `Authorization: Bearer <token>` | token বাতিল করে |

- Database এ token এর **SHA-256 hash** রাখা হয়, আসল token না।
- Error এর ধরন:
  - Validation এ ভুল থাকলে → `422 { field: ["..."] }`
  - Auth ঠিক না থাকলে → `401 { message }`

### Flow
```
Register screen → POST /api/register → users table এ নতুন row
Login screen    → POST /api/login    → token → phone এ save (shared_preferences)
Home screen     → GET /api/hello (Bearer token) → "Hello World"
Logout          → POST /api/logout   → token মুছে যায় → Login screen
```

---

## ৫. কোন file কী কাজ করে

### Backend (`backend/`)
| File | কাজ |
|---|---|
| `app/Http/Controllers/AuthController.php` | register, login, hello, logout এর logic |
| `routes/web.php` | কোন URL এ request এলে কোন function চলবে। `/hello` আর `/logout` এ `auth` middleware আছে |
| `app/Providers/AuthServiceProvider.php` | Bearer token দেখে কোন user তা বের করে |
| `app/Http/Middleware/Authenticate.php` | Token না থাকলে বা ভুল হলে JSON এ 401 ফেরত দেয় |
| `app/Models/User.php` | User model। password আর token JSON এ লুকানো থাকে |
| `bootstrap/app.php` | Facades, Eloquent আর auth চালু করে |
| `database/migrations/..._create_users_table.php` | `users` table বানায় |

### Flutter (`mobile/`)
| File | কাজ |
|---|---|
| `lib/main.dart` | App শুরু হয় এখান থেকে। token থাকলে Home, না থাকলে Login screen দেখায় |
| `lib/api.dart` | সব API call আর token save করা। Server এর address (`API_URL`) ও এখানে |
| `lib/screens/register_screen.dart` | Sign up screen |
| `lib/screens/login_screen.dart` | Login screen |
| `lib/screens/home_screen.dart` | Hello World দেখায়, সাথে Logout button |
| `test/widget_test.dart` | Widget test (`flutter test`) |

---

## ৬. সমস্যা ও সমাধান

| সমস্যা | সমাধান |
|---|---|
| `Could not find package laravel/lumen with version 11.0` | `laravel/lumen` starter package টা 10.0 এর পরে আর update হয়নি। 10 দিয়ে project বানিয়ে `composer.json` এ `"laravel/lumen-framework": "^11.0"` করে `composer install` চালান |
| `sdkmanager did not install NDK 28.2...` | উপরের **ধাপ ৮** দেখুন |
| `Could not close incremental caches ...` (Kotlin) | Project আর pub cache আলাদা drive এ (D: আর C:) থাকলে এটা হয়। `mobile/android/gradle.properties` এ `kotlin.incremental=false` দিন (এই project এ আগেই দেওয়া আছে) |
| `'package:flutter/material.dart' is deprecated` | Flutter 3.50 থেকে Material আলাদা package এ চলে গেছে। `flutter pub add material_ui` চালিয়ে import করুন `package:material_ui/material_ui.dart` (এই project এ আগেই করা আছে) |
| App এ connection error আসে | ১) Backend চালু আছে কিনা দেখুন। ২) Emulator এ address হবে `10.0.2.2:8000`, `localhost` না। ৩) `AndroidManifest.xml` এ `usesCleartextTraffic="true"` আছে কিনা দেখুন (এই project এ আগেই দেওয়া আছে) |
| প্রথম build অনেক সময় নেয় | স্বাভাবিক। প্রথমবার Gradle সব download করে বলে ~৫–১০ মিনিট লাগে, এরপরের build গুলো দ্রুত হয় |

---

## ৭. Versions (যেগুলো দিয়ে test করা হয়েছে)

| Tool | Version |
|---|---|
| PHP | 8.4.3 |
| Composer | 2.9.5 |
| Lumen framework | 11.2.0 |
| MySQL | 8.0.30 |
| Flutter / Dart | 3.50.2 / 3.14.2 |
| Android SDK Platform | 37 |
| NDK | 28.2.13676358 |

> নোট: `laravel/lumen-framework` আর maintain হয় না (abandoned)। project বড় করার পরিকল্পনা থাকলে পূর্ণ Laravel + Sanctum ব্যবহার করার কথা ভেবে দেখুন।
