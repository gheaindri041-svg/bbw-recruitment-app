# 🚀 Cara Upload ke GitHub & Download APK Otomatis

## LANGKAH 1 — Buat Repository GitHub

1. Buka https://github.com → Login
2. Klik tombol **"New"** (hijau, kanan atas)
3. Isi:
   - Repository name: `bbw-recruitment-app`
   - Visibility: **Private** ✅
   - Jangan centang "Initialize repository"
4. Klik **"Create repository"**

---

## LANGKAH 2 — Upload Project

### Cara A: Via GitHub Website (termudah, tanpa install Git)

1. Di halaman repo yang baru dibuat, klik **"uploading an existing file"**
2. Extract ZIP yang sudah didownload
3. **Drag & drop SEMUA file dan folder** ke halaman GitHub
4. Scroll bawah → tulis commit message: `Initial commit`
5. Klik **"Commit changes"**

> ⚠️ Pastikan struktur folder benar:
> ```
> .github/workflows/build_apk.yml   ← PENTING!
> lib/
> android/
> pubspec.yaml
> ```

### Cara B: Via Git (jika Git sudah terinstall)

```bash
# Buka terminal/cmd di folder bbw_flutter
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/USERNAME/bbw-recruitment-app.git
git push -u origin main
```

---

## LANGKAH 3 — Build Otomatis Berjalan

Setelah upload, GitHub Actions langsung mulai build.

1. Buka repo di GitHub
2. Klik tab **"Actions"** (menu atas)
3. Lihat workflow **"Build BBW Recruitment APK"** berjalan
4. ⏳ Tunggu ~5-8 menit sampai selesai (tanda ✅ hijau)

---

## LANGKAH 4 — Download APK

1. Klik workflow yang sudah selesai (✅)
2. Scroll ke bawah → bagian **"Artifacts"**
3. Klik **"BBW-Recruitment-APK"** → file ZIP terdownload
4. Extract ZIP → ada 2 file:
   - `BBW-Recruitment-YYYYMMDD-XXXXXXX.apk` ← **INSTALL INI** (release)
   - `BBW-Recruitment-DEBUG-...apk` ← untuk testing

---

## LANGKAH 5 — Install APK di Android

1. Transfer APK ke HP Android (via USB / WhatsApp / Google Drive)
2. Buka file APK di HP
3. Jika muncul peringatan "Install dari sumber tidak dikenal":
   - Buka **Settings → Security → Install unknown apps**
   - Izinkan untuk aplikasi file manager kamu
4. Tap **Install**
5. Buka **BBW Recruitment** ✅

---

## ❓ Jika Build Gagal

Klik workflow yang gagal (❌) → klik step yang merah → baca error log.

Error umum:
- `flutter pub get failed` → cek pubspec.yaml
- `compileSdkVersion` issue → sudah dikonfigurasi otomatis
- Timeout → klik tombol **"Re-run jobs"**

---

## 🔄 Update App Setelah Ada Perubahan

Setiap kali kamu edit kode dan push/upload ulang ke GitHub,
Actions akan otomatis build APK baru. Tinggal download lagi.
