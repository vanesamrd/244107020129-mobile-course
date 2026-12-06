# Notes App – Week 10: AI Feature Integration

Aplikasi catatan mobile berbasis Flutter dengan integrasi cerdas **AI Chat Assistant (Google Gemini API)**, penyimpanan kunci API terenkripsi menggunakan **FlutterSecureStorage**, sanitasi privasi pengguna, dan strategi **fallback offline**. Dibangun melanjutkan arsitektur bersih (*Clean Architecture / Feature-First*) dari Week 9 dengan dukungan SQLite dan Riverpod.

Nama : Vanesa Mardiana Putri
NIM : 244107020129
Kelas : TI-3G
Absen : 25

---

## 1. Konsep & Arsitektur Integrasi Fitur AI

Fitur AI pada aplikasi ini bertindak sebagai asisten catatan dan belajar mahasiswa (*AI Note & Study Companion*), yang mampu merangkum materi catatan, menyarankan ide judul, menyusun daftar tugas/to-do list, dan menjawab pertanyaan pembelajaran dengan respons terstruktur.

### Diagram Arsitektur Integrasi AI

```
+-----------------------------------------------------------------------+
|                              Flutter UI                               |
|        (NotesScreen, NoteSearchBar, NoteCard, ChatScreen, AI Chips)   |
+-----------------------------------------------------------------------+
        |                                                 ^
        | Request User                                    | Respons Terformat
        v                                                 |
+-----------------------------------------------------------------------+
|                     State Management (Riverpod)                       |
|           (notesProvider, filteredNotesProvider, chatProvider)        |
+-----------------------------------------------------------------------+
        |                                                 ^
        | Sanitasi Privasi & Panggilan                    | Hasil / Fallback
        v                                                 |
+-----------------------------------+             +---------------------+
|        AI Service Layer           |             |    Local Cache /    |
| (AiService - lib/ai/ai_service.dart)| <-------->|  Database (SQLite)  |
+-----------------------------------+             |  (Catatan Tersimpan)|
        |                           |             +---------------------+
        | Secure Storage (Hardware) | HTTPS JSON
        v                           v
+-----------------------+   +-------------------------------------------+
| FlutterSecureStorage  |   |        Google Gemini API Endpoint         |
| (Keychain / KeyStore) |   | (gemini-1.5-flash:generateContent)        |
+-----------------------+   +-------------------------------------------+
```

### Prinsip Utama Integrasi:
1. **Penyimpanan Kunci API Aman**: Kunci API Google Gemini disimpan pada secure hardware storage (`flutter_secure_storage`), tidak pernah di-hardcode ke kode sumber (`lib/`) atau diekspos ke git.
2. **Sanitasi Data Privasi**: Modul `sanitizeInput` secara otomatis mendeteksi dan menyamarkan NIK, nomor telepon, dan email sebelum dikirimkan ke cloud AI API.
3. **Penyimpanan Catatan Langsung**: Respons AI dapat langsung disimpan menjadi catatan baru ke database lokal SQLite dengan satu kali sentuh tombol *"Simpan Catatan"*.
4. **Resiliensi Jaringan & Fallback**: Jika kuota limit (HTTP 429), server error (HTTP 500), atau jaringan putus, pengguna disajikan dialog ramah dan opsi respons cerdas *Mode Offline Fallback*.

---

## 2. Fitur yang Diintegrasikan

- 🤖 **AI Asisten Catatan & Belajar**: Obrolan interaktif dengan Gemini 1.5 Flash langsung di dalam aplikasi.
- ⚡ **Quick Prompt Action Chips**: Pintasan cepat untuk:
  - 💡 *Buat ide judul catatan*
  - 📝 *Ringkas konsep materi*
  - 📅 *Buat to-do list belajar*
  - ✨ *Tips produktivitas kuliah*
- 📥 **Simpan AI ke Catatan Lokal**: Mengonversi saran/ringkasan AI langsung menjadi item catatan SQLite.
- 🔐 **Manajemen API Key In-App**: Antarmuka modal untuk mengisi, menguji koneksi (*Tes Koneksi*), menyimpan, dan menghapus API Key secara aman.
- ⏳ **Indikator Loading Animasi**: Visual feedback status "AI sedang mengetik..." dan indikator loading saat memproses.
- 📋 **Salin Pesan Cepat**: Kemudahan menyalin teks ke clipboard perangkat.
- 🔍 **Fitur Bawaan Week 9**: Search judul catatan real-time, Empty State adaptif, database SQLite lokal, dan Riverpod state.

---

## 3. Bukti Mesin Hijau (Verification & Tests)

Aplikasi telah lulus pengujian statis (**flutter analyze**), pengujian unit/widget (**flutter test**), pengujian coverage, dan **integration test** pada emulator Android. Rincian laporan Week 12 tersedia di [`../12-week-12-testing-quality-assurance/README.md`](../12-week-12-testing-quality-assurance/README.md).

### A. Output `flutter analyze`
```bash
$ flutter analyze
Analyzing 10-week-10-ai-feature-integration...
No issues found! (ran in 5.3s)
```

### B. Output `flutter test`
```bash
$ flutter test
00:02 +48: All tests passed!
```

**Ringkasan 48 skenario pengujian lulus (31 unit test + 17 widget test):**
- `test/search_filter_test.dart`: 7 unit test logika filter pencarian catatan.
- `test/note_title_validator_test.dart`: 3 unit test validasi judul catatan.
- `test/notes_notifier_test.dart`: 5 unit test repository/async (sukses, loading, error, tambah, hapus).
- `test/ai_service_test.dart`: 16 unit test sanitasi privasi, secure storage, parsing respons Gemini, error HTTP, timeout, dan offline fallback.
- `test/widget/empty_state_widget_test.dart`: 5 widget test tampilan empty state.
- `test/widget/chat_screen_test.dart`: 4 widget test AppBar, quick prompt chips, modal API key, pembersihan riwayat, dan dialog fallback.
- `test/widget/notes_screen_test.dart`: 8 widget test tampilan awal, loading, data kosong, error, daftar catatan, input tidak valid, tambah catatan, pencarian, dan hapus via swipe.

### C. Output `flutter test --coverage`
```bash
$ flutter test --coverage
00:05 +48: All tests passed!
```
Total coverage: **78,5% (694/884 baris)**. Rincian per file ada di laporan Week 12.

### D. Output integration test
```bash
$ flutter test integration_test/app_test.dart -d emulator-5554
00:00 +0: pengguna dapat menambah, mencari, dan menghapus catatan
00:10 +1: (tearDownAll)
00:11 +1: All tests passed!
```
Alur yang diuji: buka aplikasi → tambah catatan → cari catatan → hapus catatan.

---

## 4. Tabel Risiko dan Mitigasi (Privasi & Biaya)

| Kategori Risiko | Potensi Masalah | Strategi Mitigasi yang Diterapkan |
|---|---|---|
| **Bocor Kunci API** | Kunci API terekspos di repo GitHub publik atau di-decompile dari APK | 1. Kunci API **tidak pernah di-hardcode** di file kode.<br>2. Disimpan terenkripsi di `FlutterSecureStorage` (iOS Keychain / Android EncryptedSharedPreferences).<br>3. Pengguna memasukkan kunci masing-masing via UI Settings. |
| **Bocor Data Privasi Pengguna** | Pengguna tanpa sengaja mengirim NIK, nomor telepon, alamat, atau email ke server AI publik | 1. Implementasi regex rule-based filtering pada `AiService.sanitizeInput()`.<br>2. Data sensitif otomatis dimask menjadi `[NIK DIRAHASIAKAN]`, `[NO TELEPON DIRAHASIAKAN]`, dan `[EMAIL DIRAHASIAKAN]` sebelum dikirim ke API.<br>3. System prompt menginstruksikan AI untuk menolak meminta atau membocorkan data pribadi. |
| **Lonjakan Biaya API (Cost Spike)** | Request berulang tanpa batas menghabiskan kuota atau tagihan berlebih | 1. Menggunakan model efisien berbiaya rendah (`gemini-1.5-flash`).<br>2. Membatasi `maxOutputTokens: 800` pada konfigurasi request.<br>3. Menghindari pemanggilan otomatis di latar belakang (AI hanya dipanggil atas inisiasi aksi pengguna).<br>4. Memanfaatkan penyimpanan lokal SQLite untuk menyimpan output penting tanpa perlu men-generate ulang. |
| **Kegagalan Jaringan / API Down / Rate Limit (429)** | Aplikasi crash atau pengguna frustrasi ketika API tidak merespons | 1. Error handling menyeluruh menangani status 400, 401, 429, 500, hingga timeout jaringan.<br>2. Menampilkan dialog ramah pengguna (*"Layanan AI Sibuk"*).<br>3. Menyediakan mode cadangan (*Offline Fallback*) berbasis heuristik lokal perangkat. |
| **Respons Tidak Relevan / Halusinasi** | AI memberikan saran yang terlalu panjang atau keluar dari konteks catatan | 1. Menggunakan System Prompt terarah yang membatasi jawaban maksimal 2-3 paragraf/poin.<br>2. Quick Prompt Chips untuk memandu pengguna dengan prompt berkualitas. |

---

## 5. Struktur Direktori Proyek

```
10-week-10-ai-feature-integration/
├── lib/
│   ├── ai/
│   │   ├── ai_service.dart              # Service API Gemini, sanitasi, dan offline fallback
│   │   └── ai_provider.dart             # State management Riverpod untuk chat & API key
│   ├── features/
│   │   ├── chat_screen.dart             # UI Chat AI, quick chips, typing indicator, modal API key
│   │   └── notes/
│   │       ├── data/                    # SQLite repository & AppDatabase
│   │       ├── domain/                  # Pure entity Note & search use case
│   │       └── presentation/            # NotesScreen, NoteSearchBar, NoteCard, AddNoteSheet
│   └── main.dart                        # Entry point Flutter & konfigurasi tema Material 3
├── integration_test/
│   └── app_test.dart                    # Integration test alur tambah, cari, dan hapus catatan
├── test/
│   ├── ai_service_test.dart             # 16 unit tests: sanitasi data, API Gemini, fallback
│   ├── note_title_validator_test.dart   # 3 unit tests: validasi judul catatan
│   ├── notes_notifier_test.dart         # 5 unit tests: repository/async, loading, error, CRUD
│   ├── search_filter_test.dart          # 7 unit tests: logika filter judul catatan
│   ├── widget_test.dart                 # Smoke test dasar
│   ├── fakes/
│   │   └── fake_notes_repository.dart   # Fake NotesRepository untuk pengujian
│   └── widget/
│       ├── chat_screen_test.dart        # 4 widget tests: interaksi UI chat, modal API key, fallback
│       ├── empty_state_widget_test.dart # 5 widget tests: empty state visual
│       └── notes_screen_test.dart       # 8 widget tests: tampilan, loading, error, CRUD, search
├── docs/
│   └── ai-log.md                        # Log interaksi prompt sistem, user prompt, sanitasi, dan fallback
├── screenshots/                         # Bukti visual antarmuka dan mesin hijau
├── pubspec.yaml                         # Dependensi (http, flutter_secure_storage, riverpod, sqflite)
└── README.md                            # Dokumentasi lengkap proyek
```

---

## 6. Refleksi

### 1. Fitur AI mana yang Anda integrasikan dan mengapa?
> **Jawaban:**  
> Saya mengintegrasikan **AI Chat & Note Assistant** berbasis Google Gemini API ke dalam aplikasi catatan. Fitur ini dipilih karena memberikan nilai tambah yang sinergis terhadap pencatatan mobile: pengguna tidak hanya mencatat secara pasif, tetapi dapat meminta AI untuk merangkum materi kuliah yang panjang, memberikan ide judul yang menarik, menyusun to-do list tugas, serta menyimpan hasil obrolan AI langsung ke dalam catatan SQLite lokal hanya dengan satu sentuhan.

### 2. Bagaimana Anda melindungi privasi pengguna saat menggunakan AI API?
> **Jawaban:**  
> Perlindungan privasi pengguna diterapkan secara bertingkat:
> 1. **Sanitasi Data di Sisi Klien (*Client-Side Sanitization*)**: Metode `sanitizeInput()` memindai teks input pengguna menggunakan ekspresi reguler (Regex) untuk menyamarkan informasi sensitif seperti NIK (16 digit angka), nomor telepon seluler Indonesia, dan alamat email sebelum payload dikirimkan ke cloud endpoint.
> 2. **Penyimpanan Kunci API Terenkripsi**: Token API disimpan menggunakan `FlutterSecureStorage` yang memanfaatkan secure storage tingkat hardware (Keychain pada iOS/macOS dan KeyStore/EncryptedSharedPreferences pada Android), sehingga tidak dapat dicuri melalui reverse-engineering file APK.
> 3. **Instruksi Batasan pada System Prompt**: Model Gemini dibatasi melalui *system instruction* eksplisit agar tidak pernah meminta, mencatat, atau menyebarkan data identitas pribadi pengguna.

### 3. Fallback apa yang Anda sediakan jika layanan AI error?
> **Jawaban:**  
> Kami menyediakan mekanisme fallback berlapis:
> 1. **Penanganan Error Spesifik**: Status kode HTTP 401/403 (kunci belum valid), 429 (kuota rate limit), 500+ (server down), dan timeout jaringan ditangkap dan diterjemahkan menjadi pesan dialog ramah (*"Layanan AI Sibuk"*).
> 2. **Mode Offline Cerdas**: Pengguna dapat menekan tombol *"Gunakan Mode Offline"* pada dialog error. Fungsi `generateOfflineFallback()` pada `AiService` akan secara otomatis menganalisis intensi prompt pengguna (apakah meminta ringkasan, ide judul, atau to-do list) dan menyajikan panduan terstruktur secara instan tanpa memerlukan koneksi internet.
> 3. **Independensi Data Lokal**: Kegagalan pada layanan cloud AI sama sekali tidak mengganggu fungsi utama aplikasi (pembuatan, pembacaan, pencarian, dan penghapusan catatan lokal di SQLite tetap berjalan 100% normal).

### 4. Satu hal yang Anda pelajari tentang UX fitur AI di mobile?
> **Jawaban:**  
> Satu pelajaran terpenting adalah bahwa **fitur AI di mobile harus transparan, responsif, dan mudah ditindaklanjuti**. Pengguna ponsel memiliki ekspektasi waktu respons yang cepat dan ruang layar yang terbatas. Oleh karena itu:
> - Menyediakan **Quick Prompt Chips** sangat membantu pengguna karena mereka tidak perlu mengetik panjang di keyboard kecil ponsel.
> - Menyediakan **Typing Indicator** animasi memberikan kepastian visual bahwa sistem sedang bekerja dan tidak *freeze*.
> - Menyediakan tombol **"Simpan Catatan"** langsung pada bubble obrolan AI menjembatani hasil AI dengan alur kerja aplikasi secara mulus (*seamless actionability*), sehingga output AI tidak sekadar berhenti sebagai obrolan sementara.

---

## 7. Panduan Menjalankan Aplikasi

### Prasyarat
- Flutter SDK (versi >= 3.12.0)
- Emulator Android / iOS Simulator / macOS desktop runner

### Langkah Menjalankan:
```bash
# 1. Masuk ke direktori proyek
cd 10-week-10-ai-feature-integration

# 2. Unduh paket dependensi
flutter pub get

# 3. Jalankan pengujian statis dan unit test
flutter analyze
flutter test

# 4. Jalankan aplikasi pada perangkat / emulator
flutter run
```

### Konfigurasi API Key:
1. Jalankan aplikasi di emulator atau perangkat.
2. Buka layar **AI Asisten Catatan** melalui ikon kilau (✨) di kanan atas AppBar atau banner AI.
3. Ketuk ikon kunci (🔑) di pojok kanan atas.
4. Masukkan Google Gemini API Key Anda (dapat diperoleh gratis di [Google AI Studio](https://aistudio.google.com/)).
5. Tekan tombol **Tes Koneksi** untuk memverifikasi keabsahan kunci.
6. Tekan **Simpan**. Kunci akan tersimpan secara terenkripsi dan siap digunakan.

---

## 8. Implementasi Praktikum Week 12 – Testing & QA

Praktikum Week 12 diterapkan langsung pada aplikasi Week 10 ini tanpa membuat aplikasi baru dan tanpa mengubah desain UI.

### Perubahan pendukung pengujian
- `lib/features/notes/domain/note_title_validator.dart`: fungsi murni `isValidNoteTitle()`.
- `AddNoteSheet`: validasi judul memakai fungsi tersebut dan ditambahkan Key `note-title-field`, `note-body-field`, `save-note-button`, `cancel-note-button`.
- `NotesScreen`: FAB diberi Key `add-note-fab`.
- `pubspec.yaml`: menambahkan `integration_test` dari Flutter SDK.

### Perintah pengujian
```bash
flutter pub get
flutter test
flutter test --coverage
flutter analyze
flutter test integration_test/app_test.dart -d emulator-5554
```

### Hasil
- Unit + widget test: **48 lulus**.
- Integration test: **1 lulus** pada Android Emulator `emulator-5554`.
- `flutter analyze`: **No issues found**.
- Coverage: **78,5% (694/884 baris)**.
- Laporan lengkap: [`../12-week-12-testing-quality-assurance/README.md`](../12-week-12-testing-quality-assurance/README.md).

---

## 9. Implementasi Praktikum Week 14 – Deployment & Monitoring

Praktikum Week 14 tetap memakai aplikasi ini sebagai satu-satunya sumber kode. Folder `14-week-14-deployment-monitoring` menyimpan laporan, artefak lokal, dan bukti pengujian.

### Perubahan
- Versi dinaikkan menjadi **`1.0.1+3`**.
- Menambahkan `firebase_core`, `firebase_analytics`, dan `firebase_crashlytics`.
- Menambahkan lapisan `lib/core/telemetry/`:
  - `TelemetryBootstrap.initialize()` mencoba menghubungkan Firebase, menangani error fatal, dan kembali ke no-op bila konfigurasi belum tersedia.
  - `telemetryProvider` default `NoopTelemetry`, sehingga unit/widget test tidak memerlukan Firebase.
- Event Analytics non-sensitif:
  - `note_created` dengan parameter `screen_name: notes_home`.
  - `note_deleted` dengan parameter `screen_name: notes_home`.
  - Judul, isi catatan, ID, email, token, dan API key tidak dikirim.
- Memperbaiki overflow `EmptyStateWidget` pada layar pendek dengan `SingleChildScrollView`.
- `analysis_options.yaml` mengecualikan `build/**` dari analyzer.
- Menambahkan template release signing: `android/key.properties.example`, pembacaan `key.properties` di `android/app/build.gradle.kts`, dan fallback debug bila file tersebut belum ada.
- CI mendukung signing dari secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, dan `ANDROID_KEY_ALIAS`.

### Hasil pemeriksaan
- `flutter analyze --fatal-infos`: **No issues found**.
- `flutter test`: **51 lulus** (48 test lama + 3 test telemetry).
- `flutter build appbundle --release`: berhasil.
- `flutter build apk --release`: berhasil.
- Integration test di emulator: **1 lulus** setelah perbaikan overflow.
- APK release `1.0.1+3` terpasang dan diuji di emulator Pixel 9 (Android 17).

### Batasan
- Project Firebase dan akses Play Console tidak tersedia, sehingga dashboard Crashlytics/Analytics belum diverifikasi dan distribusi eksternal belum dilakukan.
- Build masih memakai **debug signing**.
- Laporan lengkap: [`../14-week-14-deployment-monitoring/docs/release-report.md`](../14-week-14-deployment-monitoring/docs/release-report.md).

---

## 10. Hardening Keamanan Week 15 – Secure Mobile Development

Praktikum Week 15 melakukan review dan hardening pada aplikasi ini. Laporan lengkap ada di [`../15-week-15-secure-mobile-development/README.md`](../15-week-15-secure-mobile-development/README.md).

### Perubahan keamanan
- **API key Gemini dipindahkan dari query string URL ke header `x-goog-api-key`** (`lib/ai/ai_service.dart`), agar tidak bocor lewat log URL/proxy.
- **Redaksi log/error terpusat** (`lib/core/security/redaction.dart`) untuk Google API key, bearer/JWT, pasangan `key=value` sensitif, email, NIK, dan nomor telepon. Dipakai sebelum `debugPrint`, Crashlytics, dan pada pesan error AI.
- **`AiService.testApiKey()`**: tombol "Tes Koneksi" menguji key tanpa menyimpannya. Key hanya disimpan saat pengguna menekan "Simpan".
- **`FlutterSecureStorage`** diinisialisasi dengan `AndroidOptions(encryptedSharedPreferences: true)`.
- **Manifest Android release**: `allowBackup=false`, `fullBackupContent=false`, `usesCleartextTraffic=false`, `networkSecurityConfig`, dan permission `INTERNET` di manifest utama.
- **Network security config** baru: menolak cleartext dan hanya mempercayai CA sistem (`android/app/src/main/res/xml/network_security_config.xml`).
- **Higiene secrets**: `.gitignore` mengabaikan `.env`, `key.properties`, `*.jks`, `*.keystore`, dan `google-services.json`.
- Build release memakai `--obfuscate --split-debug-info=build/symbols`.

### Hasil pemeriksaan
- `flutter analyze --fatal-infos`: **No issues found**.
- `flutter test`: **60 lulus** (51 test lama + 9 test keamanan baru).
- `flutter build apk --release --obfuscate --split-debug-info=build/symbols`: berhasil.
- Verifikasi `aapt2` pada APK release: `allowBackup=false`, `usesCleartextTraffic=false`, `networkSecurityConfig` aktif, `INTERNET` ada, `debuggable` tidak ada.
- Demo secure storage di emulator: nilai key uji tidak muncul plaintext; key name ikut terenkripsi; tidak muncul di logcat aplikasi.

### Risiko sisa
- Catatan masih plaintext di SQLite app-private (diterima, `R-01`).
- Certificate pinning belum diterapkan (ditunda, `R-04`).
- Release masih debug signing (terbuka, `R-05`).
- Detail: [`../15-week-15-secure-mobile-development/docs/risk-register.md`](../15-week-15-secure-mobile-development/docs/risk-register.md).
