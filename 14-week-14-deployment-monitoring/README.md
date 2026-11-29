# Week 14 – Deployment & Monitoring

Nama : Vanesa Mardiana Putri
NIM : 244107020129
Kelas : TI-3G
Absen : 25

## Ringkasan

Praktikum Week 14 menyiapkan kandidat rilis beta untuk aplikasi **Notes App** dari project Week 10 (`10-week-10-ai-feature-integration`), bukan membuat aplikasi baru. Folder ini berisi laporan, bukti, dan salinan artefak lokal.

Kandidat rilis: **1.0.1+3** (`versionName` 1.0.1, `versionCode` 3).

Yang benar-benar dilakukan:

- Menaikkan versi/build dan membangun AAB/APK release.
- Menjalankan format, `flutter analyze --fatal-infos`, 51 unit/widget test, dan 1 integration test di emulator Android.
- Memasang APK release di emulator Pixel 9 (Android 17) dan membuat catatan sebagai uji alur utama.
- Menambahkan dependensi Firebase serta lapisan telemetry untuk Crashlytics dan Analytics.
- Menemukan dan memperbaiki overflow empty state pada kandidat `+2` sebelum distribusi.

Yang belum dapat dilakukan:

- Menghubungkan project Firebase dan memverifikasi dashboard Crashlytics/Analytics (tidak ada project/kredensial).
- Distribusi Internal testing/Firebase App Distribution ke tester eksternal (tidak ada akses akun).
- Release signing produksi (masih debug key).

Laporan lengkap, temuan, keputusan, refleksi, dan langkah lanjutan ada di [`docs/release-report.md`](docs/release-report.md).

## Struktur folder

```text
14-week-14-deployment-monitoring/
├── README.md
├── docs/
│   ├── release-report.md              # Laporan rilis beta lengkap
│   ├── ai-log.md                      # Penggunaan AI dan cara verifikasinya
│   └── evidence/
│       ├── device-and-build.txt
│       ├── integration-test-1.0.1+3.log
│       └── integration-test-1.0.1+2-failed.log
├── artifacts/
│   ├── README.md
│   ├── SHA256SUMS
│   ├── app-release-1.0.1+3.aab        # lokal, di-gitignore
│   └── app-release-1.0.1+3.apk        # lokal, di-gitignore
└── screenshots/
    ├── release-1.0.1+3-home.png
    └── release-1.0.1+3-note-created.png
```

## Perubahan pada project Week 10

- `pubspec.yaml`: versi `1.0.1+3`; menambah `firebase_core`, `firebase_analytics`, `firebase_crashlytics`.
- `lib/core/telemetry/`: kontrak telemetry, bootstrap Firebase opsional, dan provider default no-op.
- `lib/main.dart`: inisialisasi telemetry sebelum `runApp`.
- `lib/features/notes/presentation/notes_provider.dart`: event non-sensitif `note_created` dan `note_deleted`.
- `lib/features/notes/presentation/widgets/empty_state_widget.dart`: perbaikan overflow.
- `test/telemetry_test.dart`: 3 test baru.
- `analysis_options.yaml`: exclude `build/**`.

## Cara mereproduksi

```bash
cd 10-week-10-ai-feature-integration
flutter pub get
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze --fatal-infos
flutter test
flutter build appbundle --release
flutter build apk --release
```

Uji perangkat:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell am start -n com.codelab.notes_app/.MainActivity
flutter test integration_test/app_test.dart -d emulator-5554
```

Verifikasi artefak:

```bash
cd 14-week-14-deployment-monitoring/artifacts
shasum -a 256 -c SHA256SUMS
```

## Catatan penting

- AAB/APK memakai **debug signing** dan tidak boleh diunggah ke Play Store publik.
- Dashboard Crashlytics/Analytics **belum diverifikasi** karena Firebase belum dikonfigurasi. Langkah konfigurasi ada di laporan bagian 5.3.
- Tidak ada bukti dashboard atau distribusi eksternal yang dibuat-buat.
- Data sensitif (isi catatan, judul, ID, kredensial, token, API key) tidak dikirim ke Analytics maupun AI.
