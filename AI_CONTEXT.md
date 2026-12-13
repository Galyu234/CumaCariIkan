# AI_CONTEXT.md — CumaCariIkan

> **Panduan Konteks Proyek untuk AI & Developer**  
> Dokumen ini dirancang agar dapat langsung ditempel/dikirim ke AI (Gemini, ChatGPT, Claude, dll.) maupun rekan tim agar langsung memahami tujuan, arsitektur, alur kerja, konfigurasi, fitur, dan konvensi kode **CumaCariIkan** tanpa harus membaca seluruh file satu per satu.

---

## 1. Identitas & Tujuan Utama Aplikasi

- **Nama Aplikasi**: `CumaCariIkan` (`project_cumacariikan`)
- **Tagline**: *"Kenali Ikan, Jelajahi Keanekaragaman"*
- **Bahasa Antarmuka**: Bahasa Indonesia
- **Target Platform**: Android (Mobile Portrait) dan Flutter Web (untuk pengujian cepat di browser)
- **Tujuan Utama**: Aplikasi identifikasi spesies ikan berbasis kecerdasan buatan (*Artificial Intelligence* / Multimodal Vision) menggunakan **Flutter**, **Firebase**, dan **Gemini AI**. Pengguna dapat mengambil foto ikan melalui kamera atau galeri, memperoleh informasi ilmiah dan taksonomi ikan dalam Bahasa Indonesia, membedakan objek ikan vs bukan ikan (`NOT_FISH`) maupun gambar buram (`UNCERTAIN`), menyimpan riwayat pemindaian, serta mengelola koleksi ikan favorit di dalam akun masing-masing secara persisten.

---

## 2. Tech Stack & Dependensi Utama (`pubspec.yaml`)

| Lapisan | Teknologi / Package | Fungsi |
| :--- | :--- | :--- |
| **Framework & Bahasa** | Flutter & Dart (`sdk: ^3.11.4`) | UI reaktif lintas platform (null-safety) |
| **State Management** | `provider: ^6.1.2` | Mengelola state `AuthProvider`, `ScanProvider`, `AlbumProvider`, `ProfileProvider` |
| **Navigasi** | `go_router: ^14.8.1` | Declarative routing (`AppRoutes`) |
| **Firebase Core & Auth** | `firebase_core: ^3.13.0`, `firebase_auth: ^5.6.0` | Autentikasi Email & Password, manajemen sesi, ganti/reset password |
| **Database Utama** | `cloud_firestore: ^5.6.6` | Penyimpanan per-user: profil (`users/{uid}`), riwayat & favorit (`users/{uid}/scans/{scanId}`), album (`users/{uid}/albums/{albumId}`) |
| **Storage & Fallback Foto** | `firebase_storage: ^12.4.4` + `image: ^4.5.3` | Upload foto ke Storage jika aktif; jika Storage tidak aktif (404), otomatis dikompresi menjadi `data:image/jpeg;base64,...` dan disimpan ke Firestore |
| **AI Vision Engine** | `http: ^1.2.0`, `firebase_ai: ^2.3.0`, `google_generative_ai: ^0.4.6` | Analisis gambar multimodal dengan output JSON terstruktur & auto-fallback multi-model |
| **Kamera & Media** | `camera: ^0.11.1`, `image_picker: ^1.1.2`, `cached_network_image: ^3.4.1` | Akses kamera perangkat, pilih foto galeri, pratinjau & render gambar |
| **Utilitas** | `intl: ^0.20.2`, `uuid: ^4.5.1`, `path_provider: ^2.1.5` | Format tanggal, generator UUID v4, path lokal |

---

## 3. Desain Sistem & Identitas Visual

Aplikasi mengusung tema **Kelautan & Samudra (Ocean Blue & Dark Teal)**:
- **Primary Dark Teal**: `#0D4B56` (`AppColors.primaryDark`)
- **Secondary Teal**: `#0F5C6A` (`AppColors.secondaryTeal`)
- **Ocean Blue (Aksen Utama)**: `#00B4D8` (`AppColors.oceanBlue`, sekaligus alias `AppColors.mintGreen`)
- **Background**: `#F8FAFC` (`AppColors.background`)
- **Surface**: `#FFFFFF` (`AppColors.surface`)
- **Text Primary / Secondary**: `#17343A` / `#718096`
- **Success / Info**: `#0284C7` (latar `#E0F2FE`)
- **Error**: `#E53E3E` (latar `#FFF5F5`)
- **Tipografi**: Font lokal `Poppins` (Regular, Medium, SemiBold, Bold di `assets/fonts/`).

---

## 4. Arsitektur & Struktur Folder (`lib/`)

```text
lib/
├── main.dart                           # Entry point: orientasi portrait, Firebase.initializeApp, MultiProvider
├── firebase_options.dart               # Konfigurasi Firebase untuk Android & Web (projectId: cumacariikan)
├── core/
│   ├── constants/
│   │   ├── app_colors.dart             # Palet warna Ocean Blue & Dark Teal
│   │   └── app_constants.dart          # API key Gemini, konstanta koleksi Firestore, label habitat & status
│   ├── routes/
│   │   └── app_routes.dart             # Konfigurasi GoRouter untuk seluruh screen
│   ├── theme/
│   │   └── app_theme.dart              # Material 3 ThemeData (Poppins, input, button, card)
│   ├── utils/
│   │   └── image_helper.dart           # Helper universal render gambar (Uint8List, base64 Data URI, HTTP/Blob URL)
│   └── widgets/                        # Reusable widgets (CustomButton, CustomTextField, EmptyState, ErrorState, LoadingWidget)
├── models/
│   ├── user_model.dart                 # Model data akun pengguna (uid, name, email, photoUrl)
│   ├── scan_model.dart                 # Model hasil scan AI (status, taksonomi, confidencePercentage, isFavorite, dll.)
│   ├── fish_model.dart                 # Model katalog spesies
│   ├── album_model.dart                # Model album koleksi
│   └── album_item_model.dart           # Model item relasi album
├── services/
│   ├── auth_service.dart               # Wrapper FirebaseAuth (login, register, reset password, logout, error Bahasa Indonesia)
│   ├── firestore_service.dart          # Operasi CRUD Cloud Firestore (users, scans, favorite, albums)
│   ├── gemini_service.dart             # Integrasi Gemini AI REST/SDK dengan auto-fallback multi-model & discovery dinamis
│   ├── image_service.dart              # Kompresi JPEG & generator thumbnail ringkas base64 Data URI
│   └── storage_service.dart            # Upload ke Firebase Storage dengan fallback otomatis ke base64 Data URI
├── providers/
│   ├── auth_provider.dart              # State login/register + pemulihan profil Firestore otomatis
│   ├── scan_provider.dart              # Sinkronisasi real-time riwayat & favorit per UID, plus proses scan AI
│   ├── profile_provider.dart           # Pembaruan nama & foto profil pengguna
│   └── album_provider.dart             # State pengelolaan album kustom
├── navigation/
│   └── main_navigation.dart            # IndexedStack + Bottom Navigation 5 slot (Beranda, Album, Pindai AI, Riwayat, Profil)
└── features/
    ├── auth/                           # splash_screen, login_screen, register_screen, forgot_password_screen
    ├── home/                           # home_screen (Sapaan, Hero AI, 2 Bar Statistik, Ikan Terakhir Dicari, Grid Favorit)
    ├── scanner/                        # scanner_screen, image_preview_screen, scan_result_screen
    ├── collection/                     # collection_screen, album_detail_screen, create_album_screen
    ├── history/                        # history_screen (Riwayat dinamis dari Firestore + pencarian)
    ├── profile/                        # profile_screen, edit_profile_screen, settings_screen (Info Model AI)
    └── fish_detail/                    # fish_detail_screen
```

---

## 5. Alur Kerja Utama (Application Flow)

### A. Alur Autentikasi & Sinkronisasi Akun
1. `SplashScreen` memeriksa status login melalui `AuthProvider.isAuthenticated`.
2. Jika belum login → `LoginScreen` (bisa ke `RegisterScreen` atau `ForgotPasswordScreen`).
3. Saat `signIn` / `register` berhasil:
   - `AuthProvider.fetchUserProfile(uid)` mengambil dokumen `users/{uid}` dari Firestore. Jika akun Auth sudah ada tetapi dokumen Firestore belum ada, sistem otomatis membuatkan dokumen profilnya.
   - `ScanProvider` mendengarkan perubahan autentikasi (`authStateChanges()`) dan langsung memanggil `loadUserScans(uid)` untuk memuat seluruh riwayat & status favorit dari `users/{uid}/scans` secara *real-time*.

### B. Alur Pemindaian & Identifikasi AI (`Pindai AI`)
1. Pengguna masuk ke `ScannerScreen`:
   - Jika izin/stream kamera belum aktif (umum di browser web), tampil tombol eksplisit **"Aktifkan Kamera"** di tengah frame untuk memicu inisialisasi ulang kamera.
   - Pengguna dapat memotret dengan kamera atau memilih foto lewat tombol **Galeri** (`image_picker`).
2. Foto dibawa ke `ImagePreviewScreen`:
   - Saat menekan **"Identifikasi Sekarang"**, `scanProvider.clearCurrentScan()` dipanggil untuk mereset state hasil sebelumnya.
3. `ScanProvider.identifyImage(...)` menjalankan pipeline:
   - **Kompresi**: `ImageService.compressAndResizeBytes` mengecilkan gambar (>800 KB) ke maks 1024px.
   - **Analisis AI (`GeminiService.analyzeImage`)**:
     - Prioritas 1 menggunakan Direct Google AI REST API (`timeout 8s` per model) dengan daftar model berurutan (`gemini-3.5-flash-lite`, `gemini-3.6-flash`, `gemini-3.1-flash-lite`, `gemini-flash-lite-latest`, `gemini-flash-latest`, `gemini-3.8-flash`, `gemini-3.7-flash`, `gemini-3.5-flash`, `gemini-4-hydrogen`).
     - Model terakhir yang sukses (`_lastWorkingModel`) disimpan di memori agar pemindaian selanjutnya langsung memakai model tersebut.
     - Jika satu model gagal/timeout/429/503/JSON rusak, otomatis langsung berpindah ke model berikutnya; jika seluruh daftar statis gagal, `_discoverActiveModels` mencari model aktif dari API `/v1beta/models`, lalu fallback ke `FirebaseAI` & `google_generative_ai` SDK.
     - **Tidak ada data fallback ikan palsu**: jika semua gagal, error `AI_SERVICE_ERROR` ditampilkan ke pengguna.
   - **Penyimpanan Gambar**: `StorageService.uploadScanImageBytes` mencoba Firebase Storage (timeout 3s). Karena bucket Storage bisa tidak tersedia (404), otomatis dikompresi menjadi thumbnail `data:image/jpeg;base64,...` (`maxDimension: 420`, `quality: 65`) agar foto ikan tetap tersimpan permanen di Firestore.
   - **Simpan Firestore**: `FirestoreService.addScan` menyimpan dokumen ke `users/{uid}/scans/{scanId}` dengan `SetOptions(merge: true)`.
4. `ScanResultScreen` menampilkan:
   - Status identifikasi: `FISH_IDENTIFIED`, `UNCERTAIN`, atau `NOT_FISH`.
   - Foto ikan, badge persentase **Keyakinan AI** (`confidencePercentage`), nama umum, nama ilmiah, famili, habitat (`Air Tawar`, `Air Laut`, `Air Payau`), deskripsi, karakteristik fisik, ekologi (persebaran, ukuran umum spesies, status konservasi), dan fakta menarik.
   - Tombol **Simpan ke Album** memanggil `scanProvider.toggleFavorite(scanId)` yang langsung memperbarui `isFavorite` di Cloud Firestore.

### C. Alur Beranda, Album, Riwayat & Profil
- **Beranda (`HomeScreen`)**:
  - Header logo & avatar dinamis pengguna (tanpa tombol notifikasi).
  - Hero card dengan tombol **Buka Kamera** dan **Dari Galeri**.
  - **2 Bar Statistik**: `Total Koleksi` (jumlah ikan favorit) dan `Riwayat Pencarian` (jumlah total pemindaian).
  - Kartu **Ikan Terakhir Dicari**: menampilkan thumbnail foto asli ikan terbaru yang dipindai (jika ada riwayat), dapat diklik untuk membuka detailnya.
  - Filter chip (`Semua Koleksi`, `Air Tawar`, `Air Laut`) & grid **Album Koleksi Saya** (hanya ikan yang ditandai favorit).
- **Album (`CollectionScreen`)**: menampilkan koleksi ikan favorit dari `scanProvider.favorites` lengkap dengan foto asli & filter habitat (`Semua Album`, `Air Tawar`, `Air Laut`, `Air Payau`).
- **Riwayat (`HistoryScreen`)**: menampilkan seluruh riwayat pemindaian dari `scanProvider.scanHistory` (termasuk `NOT_FISH` dan `UNCERTAIN`) secara dinamis dengan thumbnail foto, pencarian nama/latin, persentase AI, dan timestamp.
- **Profil (`ProfileScreen`, `EditProfileScreen`, `SettingsScreen`)**:
  - `ProfileScreen`: profil pengguna standar (`Profil Pengguna`), foto avatar dinamis, menu *Informasi Model AI*, dan *Logout*.
  - `EditProfileScreen`: ubah nama lengkap, ubah foto profil dari galeri (disimpan sebagai URL Storage atau Data URI di Firestore `users/{uid}`), tampilan email (read-only), serta fitur **Ganti Password** (`reauthenticateWithCredential` + `updatePassword` di Firebase Auth).
  - `SettingsScreen`: halaman informatif mengenai model Gemini Multi-Model AI (spesifikasi & kemampuan).

---

## 6. Konfigurasi & Environment yang Dibutuhkan

1. **Firebase Project (`cumacariikan`)**:
   - File Android: `android/app/google-services.json` sudah ada di repositori.
   - File Konfigurasi Flutter: `lib/firebase_options.dart` sudah dikonfigurasi untuk Android dan Web.
   - **Firebase Authentication**: Pastikan metode **Email/Password** berstatus **Enabled** di Firebase Console → *Authentication → Sign-in method*.
   - **Cloud Firestore & Rules**: Pastikan database Cloud Firestore aktif dan **Rules** pada `firestore.rules` sudah dipublikasikan di Firebase Console → *Firestore Database → Rules* (jangan gunakan `allow read, write: if false;`).
   - **Firebase Storage**: Opsional. Jika belum diaktifkan di Firebase Console (404), aplikasi **tetap berjalan normal** karena otomatis menyimpan thumbnail terkompresi ke Cloud Firestore.
2. **Gemini API Key**:
   - Dikonfigurasi di `lib/core/constants/app_constants.dart` melalui `String.fromEnvironment('GEMINI_API_KEY', defaultValue: ...)`.
   - Untuk produksi/rilis APK, sangat disarankan memanggil `flutter build apk --dart-define=GEMINI_API_KEY=KEY_ANDA` atau menggunakan Firebase App Check + secret manager agar tidak menyimpan API key sensitif di repo publik.

---

## 7. Konvensi Komentar Penanda `#` pada Kode

Untuk mempermudah pelacakan blok logika di seluruh file proyek tanpa merusak sintaks compiler Dart:
- **File Dart (`.dart`)**: Bahasa Dart tidak mendukung komentar `#` berdiri sendiri (Dart memakai `//` atau `/* ... */`). Oleh karena itu, seluruh blok utama di file `.dart` diberi penanda standar **`// # bagian ...`** (misalnya: `// # bagian inisialisasi aplikasi dan Firebase`, `// # kode bagian login dan sinkronisasi data akun`, `// # bagian validasi input`, `// # bagian alur utama analisis gambar ikan dengan auto-fallback`, `// # bagian operasi riwayat scan dan favorit di Firestore`). Format `// # ...` aman 100% di Dart analyzer dan mudah dicari melalui pencarian `# bagian`.
- **File YAML (`pubspec.yaml`, `analysis_options.yaml`)**: Menggunakan komentar `# ...` secara langsung sesuai standar YAML.

---

## 8. Cara Menjalankan di Komputer Baru (Setelah Ekstrak `.zip`)

```bash
cd project_cumacariikan
flutter pub get
flutter analyze --no-pub
# Menjalankan di emulator/HP Android:
flutter run
# Atau menjalankan di Chrome Web:
flutter run -d chrome
```
