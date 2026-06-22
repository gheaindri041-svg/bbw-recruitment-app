# 📱 BBW Recruitment — Flutter Mobile App

Aplikasi Android/iOS untuk platform rekrutmen BBW yang terhubung ke
`https://recruitment.bersamawarna.group`

---

## 📁 Struktur Project

```
bbw_flutter/
├── lib/
│   ├── main.dart                         # Entry point + routing
│   ├── utils/app_theme.dart              # Theme, warna, routes
│   ├── services/
│   │   ├── api_service.dart              # HTTP client
│   │   └── auth_service.dart            # Login/logout/token
│   ├── widgets/common_widgets.dart       # Widget reusable
│   └── screens/
│       ├── auth/
│       │   ├── splash_screen.dart
│       │   └── auth_screens.dart         # Login + Register
│       ├── admin/
│       │   ├── admin_dashboard.dart
│       │   └── hrd_trainer_dashboard.dart
│       └── pelamar/
│           ├── pelamar_dashboard.dart
│           ├── lowongan_screens.dart
│           ├── training_screens.dart
│           └── other_screens.dart        # Lamaran,Interview,Berkas,Notif,Profil
│
├── CI3_Api_Controller.php               # ← Copy ke application/controllers/Api.php
├── CI3_routes_tambahan.php              # ← Tambahkan ke application/config/routes.php
└── migration_api_token.sql              # ← Jalankan di MySQL
```

---

## 🔧 LANGKAH SETUP

### Step 1 — Setup Backend (CI3)

**1a. Jalankan SQL migration:**
```sql
-- Di phpMyAdmin / MySQL Workbench, jalankan:
ALTER TABLE `pengguna` 
ADD COLUMN `api_token` VARCHAR(64) NULL AFTER `status`,
ADD COLUMN `token_created` DATETIME NULL AFTER `api_token`;

CREATE INDEX idx_api_token ON pengguna(api_token);
```

**1b. Copy API Controller:**
```
Salin file CI3_Api_Controller.php
→ ke application/controllers/Api.php
```

**1c. Tambahkan routes ke `application/config/routes.php`:**
```
Salin isi CI3_routes_tambahan.php
→ paste di application/config/routes.php (sebelum baris terakhir)
```

**1d. Test API di browser/Postman:**
```
POST https://recruitment.bersamawarna.group/api/auth/login
Body: { "email": "admin@bbw.com", "password": "password" }
```

---

### Step 2 — Setup Flutter

**2a. Install Flutter SDK:**
https://flutter.dev/docs/get-started/install/windows

**2b. Buat project baru:**
```bash
flutter create bbw_recruitment
cd bbw_recruitment
```

**2c. Salin semua file dari folder `lib/` ke project Flutter**

**2d. Update `pubspec.yaml` dengan dependencies berikut:**
```yaml
dependencies:
  http: ^1.1.0
  shared_preferences: ^2.2.2
  provider: ^6.1.1
  intl: ^0.19.0
  image_picker: ^1.0.7
  file_picker: ^6.1.1
  url_launcher: ^6.2.4
  cached_network_image: ^3.3.1
  shimmer: ^3.0.0
  fl_chart: ^0.66.2
```

**2e. Install dependencies:**
```bash
flutter pub get
```

**2f. Setup Android Internet Permission di `android/app/src/main/AndroidManifest.xml`:**
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
```

**2g. Jalankan:**
```bash
flutter run
```

---

### Step 3 — Build APK

```bash
# Debug APK (untuk testing):
flutter build apk --debug

# Release APK:
flutter build apk --release

# Output di:
# build/app/outputs/flutter-apk/app-release.apk
```

---

## 📱 Fitur per Role

| Fitur | Admin | HRD | Trainer | Pelamar |
|-------|-------|-----|---------|---------|
| Dashboard dengan statistik | ✅ | ✅ | ✅ | ✅ |
| Kelola Lowongan | ✅ | ✅ | — | Lihat |
| Review Lamaran | ✅ | ✅ | — | Milik sendiri |
| Verifikasi Berkas | ✅ | ✅ | — | Upload |
| Jadwal Interview | ✅ | ✅ | — | Jadwal sendiri |
| Kelola Training | ✅ | — | ✅ | Ikuti |
| Manajemen Pengguna | ✅ | — | — | — |
| Notifikasi | ✅ | ✅ | ✅ | ✅ |
| Profil | ✅ | ✅ | ✅ | ✅ |

---

## 🔑 Endpoint API

```
POST /api/auth/login
POST /api/auth/register

GET  /api/admin/dashboard
GET  /api/hrd/dashboard
GET  /api/trainer/dashboard
GET  /api/pelamar/dashboard

GET  /api/lowongan
GET  /api/lowongan/{id}

GET  /api/lamaran
POST /api/lamaran/apply

GET  /api/interview

GET  /api/training
GET  /api/training/{id}/materi

GET  /api/berkas

GET  /api/notifikasi
GET  /api/profil
```

Header yang diperlukan untuk semua endpoint (kecuali login/register):
```
X-Auth-Token: {token_dari_login}
```

---

## ⚠️ Catatan Penting

1. **CORS** — Jika ada error CORS saat development, pastikan header di `Api.php` sudah ada
2. **HTTPS** — Backend sudah HTTPS, tidak ada masalah di Android
3. **Token Expire** — Token saat ini tidak expire. Bisa tambahkan logic expire di `_requireAuth()`
4. **Password lama** — Jika user lama pakai `md5()`, perlu migration password ke `bcrypt`
