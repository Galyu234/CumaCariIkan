# 🐟 CumaCariIkan — Aplikasi Pengenal Spesies Ikan Berbasis AI

> **"Kenali Ikan, Jelajahi Keanekaragaman"**  
> Aplikasi mobile & web berbasis AI untuk identifikasi spesies ikan dan biota air menggunakan Flutter, Firebase, dan Gemini AI.

---

## 📌 1. Deskripsi Aplikasi

**CumaCariIkan** adalah aplikasi berbasis kecerdasan buatan (*Artificial Intelligence*) yang memungkinkan pengguna mengidentifikasi spesies ikan secara instan melalui kamera atau unggahan foto dari galeri.

Aplikasi dirancang dengan desain modern bernuansa samudra (*Dark Teal* `#0D4B56` dan *Ocean Blue* `#00B4D8`) serta antarmuka berbahasa Indonesia.

### Fitur Utama:
1. **AI Vision Fish Recognition (Auto-Fallback Multi-Model)**: Mengidentifikasi spesies ikan dari foto menggunakan model multimodal Gemini AI dengan *structured JSON output* dan perpindahan model cadangan otomatis jika salah satu model sibuk.
2. **Validasi Tiga Status**:
   - `FISH_IDENTIFIED`: Objek merupakan ikan dan spesies berhasil dikenali lengkap dengan persentase keyakinan AI.
   - `UNCERTAIN`: Objek kemungkinan ikan namun gambar kurang jelas / belum dapat dipastikan.
   - `NOT_FISH`: Objek utama bukan ikan (menghindari kesalahan identifikasi).
3. **Beranda & Album Koleksi Favorit**: Statistik dinamis (*Total Koleksi* dan *Riwayat Pencarian*), kartu *Ikan Terakhir Dicari* dengan foto asli, serta filter habitat (*Semua, Air Tawar, Air Laut, Air Payau*).
4. **Riwayat Pemindaian Persisten**: Mencatat seluruh hasil scan per akun beserta thumbnail foto, waktu scan, dan persentase keyakinan AI di Cloud Firestore.
5. **Autentikasi & Profil Pengguna**: Login, registrasi, lupa password, ganti foto profil, serta ganti password yang terhubung langsung ke Firebase Authentication.

---

## 🛠️ 2. Arsitektur & Teknologi

| Komponen | Teknologi | Keterangan |
| :--- | :--- | :--- |
| **Framework** | Flutter (Dart 3.x) | Null-safety, Reactive UI (Android & Web) |
| **State Management** | `provider` | `AuthProvider`, `ScanProvider`, `AlbumProvider`, `ProfileProvider` |
| **Routing / Navigasi** | `go_router` | Declarative routing (`AppRoutes`) |
| **Backend & Database** | Cloud Firestore | Database NoSQL terisolasi per UID pengguna |
| **File Storage & Fallback** | Firebase Storage + Base64 Thumbnail | Upload ke Storage jika aktif; fallback thumbnail ringkas ke Firestore |
| **Autentikasi** | Firebase Authentication | Email & Password |
| **AI Vision Engine** | Gemini AI REST API + `firebase_ai` + `google_generative_ai` | JSON terstruktur & auto-fallback multi-model |
| **Kamera & Media** | `camera`, `image_picker`, `image` | Akses kamera, galeri, kompresi JPEG |
| **Typography** | Poppins (Asset Font) | Regular, Medium, SemiBold, Bold |

---

## 🔒 3. Catatan Keamanan Konfigurasi (Penting!)

> ⚠️ **Catatan Penting Sebelum Menjalankan Repo Ini:**
> Demi keamanan, file konfigurasi Firebase (**`android/app/google-services.json`**, **`lib/firebase_options.dart`**, dan **`ios/Runner/GoogleService-Info.plist`**) serta nilai **Gemini API Key** sengaja **dikecualikan** melalui `.gitignore` dan tidak di-upload ke repository GitHub ini.

Untuk menjalankan proyek di komputer lokal setelah `git clone`:

1. **Siapkan Konfigurasi Firebase Anda Sendiri**:
   ```bash
   # Install/login Firebase CLI dan aktifkan FlutterFire CLI
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli

   # Generate ulang lib/firebase_options.dart dan google-services.json
   flutterfire configure --project=nama-project-firebase-anda
   ```
2. **Siapkan Gemini API Key**:
   - Lihat contoh pada file [`.env.example`](.env.example).
   - Jangan menulis API key langsung ke dalam source code; kirimkan melalui parameter `--dart-define=GEMINI_API_KEY=...` saat menjalankan atau mem-build aplikasi.

---

## 🚀 4. Cara Menjalankan Project

### Prasyarat:
- Flutter SDK (versi >= 3.22.0)
- Android Studio / VS Code dengan ekstensi Flutter
- Project Firebase aktif (Authentication Email/Password & Cloud Firestore sudah diaktifkan)
- Gemini API Key dari Google AI Studio

### Langkah-langkah:
1. Clone repository dan masuk ke direktori proyek:
   ```bash
   git clone https://github.com/Galyu234/CumaCariIkan.git
   cd CumaCariIkan
   ```
2. Pasang dependensi:
   ```bash
   flutter pub get
   ```
3. Generate konfigurasi Firebase Anda (`flutterfire configure`), lalu jalankan pemeriksaan kode:
   ```bash
   flutter analyze --no-pub
   ```
4. Jalankan aplikasi dengan menyuntikkan Gemini API Key:
   ```bash
   # Di Android / Emulator:
   flutter run --dart-define=GEMINI_API_KEY=KEY_GEMINI_ANDA

   # Di Browser Chrome (Flutter Web):
   flutter run -d chrome --dart-define=GEMINI_API_KEY=KEY_GEMINI_ANDA
   ```

---

## ☁️ 5. Pengaturan Firebase Console

1. **Authentication**: Aktifkan metode **Email/Password** di *Firebase Console → Authentication → Sign-in method*.
2. **Cloud Firestore**: Buat database lalu publikasikan aturan dari file [`firestore.rules`](firestore.rules) pada menu *Firestore Database → Rules* (atau jalankan `firebase deploy --only firestore:rules`).
3. **Firebase Storage (Opsional)**: Jika Storage belum diaktifkan, aplikasi tetap menyimpan thumbnail foto ikan dan foto profil secara aman di Cloud Firestore.

---

## 📦 6. Cara Membangun APK Rilis

```bash
flutter build apk --release --dart-define=GEMINI_API_KEY=KEY_GEMINI_ANDA
```
Berkas APK akan dihasilkan di:
`build/app/outputs/flutter-apk/app-release.apk`

---

## 📚 7. Dokumentasi Tambahan

- Lihat [`AI_CONTEXT.md`](AI_CONTEXT.md) untuk dokumentasi konteks teknis lengkap (arsitektur `lib/`, alur data detail, dan konvensi penanda kode `// # bagian ...`).
