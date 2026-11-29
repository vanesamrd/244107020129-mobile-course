# Laporan Rilis Beta – Notes App 1.0.1+3

Nama : Vanesa Mardiana Putri
NIM : 244107020129
Kelas : TI-3G
Absen : 25

Tanggal pemeriksaan : 29 November 2026
Aplikasi : Notes App (`10-week-10-ai-feature-integration`)
Kandidat rilis : **1.0.1+3** (`versionName` 1.0.1, `versionCode` 3)
Basis commit : `65b0f32` (`docs(week-13): add CI run screenshots as evidence`) + perubahan working tree Week 14 yang **belum di-commit**

> Catatan kejujuran: laporan ini membedakan dengan jelas antara yang **benar-benar dijalankan** dan yang **belum dapat dijalankan** karena tidak ada akses Firebase/Play Console. Tidak ada tangkapan layar dashboard atau bukti distribusi eksternal yang dibuat-buat.

---

## 1. Ringkasan keputusan

| Aspek | Status | Keputusan |
|---|---|---|
| Pemeriksaan lokal (format, analyze, 51 test) | Lulus | Lanjut ke build |
| Build release AAB dan APK | Lulus | Artefak disimpan lokal |
| Uji instalasi release di emulator Android | Lulus | Lanjut uji alur utama |
| Integration test alur tambah/cari/hapus | Lulus setelah perbaikan | Lanjut |
| Crashlytics + Analytics | Kode siap, **belum terhubung ke project Firebase** | **Tahan** klaim monitoring |
| Distribusi Internal testing / Firebase App Distribution | **Belum dilakukan** (tidak ada akses akun) | Tahan perluasan beta |
| Signing release | Template tersedia, artefak uji masih **debug key** | Tahan rilis publik sampai keystore/secrets diisi |

**Keputusan rilis:** kandidat **layak dilanjutkan untuk pengujian internal teknis**, tetapi **belum boleh diperluas** ke tester eksternal atau publik sampai Firebase terkonfigurasi, release signing disiapkan, dan umpan balik tester nyata dikumpulkan.

---

## 2. Kandidat rilis dan ketertelusuran

### 2.1 Versi

`pubspec.yaml`:

```yaml
version: 1.0.1+3
```

- `1.0.1` = patch dari `1.0.0`, berisi perbaikan layout dan penambahan telemetry.
- `+3` = build number final setelah kandidat `+2` ditolak pada uji perangkat (lihat temuan F-01).
- Kandidat `+2` tidak didistribusikan. Build `+3` adalah artefak yang diuji dan disimpan.

### 2.2 Commit dan tag

- HEAD saat pengerjaan: `65b0f32`.
- Perubahan Week 14 masih di working tree dan **belum di-commit**.
- Setelah perubahan direview dan di-commit, tag yang disarankan: **`v1.0.1`**.
- Tag harus dibuat pada commit yang sama dengan AAB final agar source, hash artefak, dan laporan dapat ditelusuri.

### 2.3 Perubahan kode utama

| File | Perubahan |
|---|---|
| `lib/core/telemetry/telemetry.dart` | Kontrak `Telemetry`, `NoopTelemetry`, `FirebaseTelemetry`, nama event |
| `lib/core/telemetry/telemetry_bootstrap.dart` | Inisialisasi Firebase opsional, `FlutterError.onError`, `PlatformDispatcher.onError` |
| `lib/core/telemetry/telemetry_provider.dart` | Provider default `NoopTelemetry` agar test tidak menyentuh Firebase |
| `lib/main.dart` | `await TelemetryBootstrap.initialize()` dan override provider |
| `lib/features/notes/presentation/notes_provider.dart` | Event `note_created` dan `note_deleted` tanpa isi catatan |
| `lib/features/notes/presentation/widgets/empty_state_widget.dart` | Perbaikan overflow dengan `SingleChildScrollView` |
| `analysis_options.yaml` | Exclude `build/**` dari analyzer |
| `pubspec.yaml` | `firebase_core`, `firebase_analytics`, `firebase_crashlytics`, versi `1.0.1+3` |
| `test/telemetry_test.dart` | 3 test event telemetry dan default no-op |

---

## 3. Pemeriksaan dan build

### 3.1 Perintah yang dijalankan

```bash
flutter pub get
dart format lib test integration_test
flutter analyze --fatal-infos
flutter test
flutter build appbundle --release
flutter build apk --release
```

### 3.2 Hasil

| Pemeriksaan | Hasil |
|---|---|
| `dart format lib test integration_test` | 31 file, 0 perubahan |
| `flutter analyze --fatal-infos` | **No issues found!** |
| `flutter test` | **51 test lulus** (sebelumnya 48; +3 test telemetry) |
| `flutter build appbundle --release` | **Berhasil**, `build/app/outputs/bundle/release/app-release.aab` |
| `flutter build apk --release` | **Berhasil**, `build/app/outputs/flutter-apk/app-release.apk` |

### 3.3 Artefak

| Artefak | Ukuran | SHA-256 |
|---|---:|---|
| AAB `app-release-1.0.1+3.aab` | 52,9 MB | `95f1c872179da9dc80a434333f2400ef0fa21ad2e89acafe77000e7421fe9c9c` |
| APK `app-release-1.0.1+3.apk` | 52,8 MB | `77633f3b57734ea2e953b4ed03acf3e0762ff2cb18d32f8b0a0cf6091d3affe6` |

Salinan lokal tersedia di `14-week-14-deployment-monitoring/artifacts/`. File biner **di-gitignore** dan tidak boleh dibagikan publik.

Verifikasi signature APK:

```text
V2 Signer: certificate DN: C=US, O=Android, CN=Android Debug
certificate SHA-256 digest: e17d162a89fd09ab73bb8ed2d5a4d321ab51220cdd8b560c9b546944866bdb3f
```

Artinya build masih memakai **debug key**. Ini blocker untuk rilis publik.

### 3.4 CI

- Pipeline Week 13 terakhir sukses pada run `44975452199`, commit `ae3adfa`.
- Perubahan Week 14 sudah di-commit lokal, tetapi **belum di-push**, sehingga CI GitHub **belum dijalankan ulang** untuk commit tersebut.
- Pemeriksaan lokal di atas setara dengan langkah CI (format, analyze, test, build APK/AAB).
- Jangan mengklaim CI sukses untuk commit yang belum ada.

### 3.5 Template signing dan CI

- Ditambahkan `android/key.properties.example` dan pembacaan `key.properties` pada `android/app/build.gradle.kts`.
- Jika `key.properties` ada, build release memakai signing produksi; jika tidak, build memakai debug fallback.
- Workflow CI sekarang dapat membuat `key.properties` dan keystore dari secrets:
  - `ANDROID_KEYSTORE_BASE64`
  - `ANDROID_KEYSTORE_PASSWORD`
  - `ANDROID_KEY_PASSWORD`
  - `ANDROID_KEY_ALIAS`
- Selama secrets belum diisi, CI tetap build dengan debug fallback dan mencetak mode signing tanpa membocorkan nilai secret.
- Panduan lengkap: [`signing-setup.md`](signing-setup.md).

---

## 4. Distribusi dan pengujian perangkat

### 4.1 Status distribusi

Akses Google Play Console dan project Firebase tidak tersedia pada lingkungan pengerjaan. Sesuai panduan, distribusi privat didemonstrasikan secara lokal:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell am start -n com.codelab.notes_app/.MainActivity
```

Ini **bukan** distribusi beta eksternal. Tidak ada tester eksternal yang diundang dan tidak ada tautan opt-in. Keterbatasan ini dicatat, bukan disamarkan.

### 4.2 Perangkat uji

| Item | Nilai |
|---|---|
| Perangkat | Android Emulator `emulator-5554` |
| Model | `sdk_gphone16k_arm64` (Pixel 9 AVD) |
| OS | Android 17 |
| Resolusi | 1080 × 2424 |
| Aplikasi terpasang | `com.codelab.notes_app` |
| `versionName` / `versionCode` | `1.0.1` / `3` |
| `minSdk` / `targetSdk` | 24 / 36 |

### 4.3 Bukti pengujian

- `screenshots/release-1.0.1+3-home.png` – aplikasi release terbuka, empty state tampil tanpa overflow.
- `screenshots/release-1.0.1+3-note-created.png` – catatan `Catatan beta 1.0.1` berhasil dibuat pada build release.
- `docs/evidence/device-and-build.txt` – versi paket, perangkat, hash, dan signature.
- `docs/evidence/integration-test-1.0.1+3.log` – integration test lulus.
- `docs/evidence/integration-test-1.0.1+2-failed.log` – bukti kegagalan kandidat `+2` sebelum perbaikan.

Integration test final:

```text
00:00 +0: pengguna dapat menambah, mencari, dan menghapus catatan
00:07 +1: (tearDownAll)
00:07 +1: All tests passed!
```

Alur yang diverifikasi: buka aplikasi → tambah catatan → cari catatan → hapus catatan.

### 4.4 Catatan log perangkat

Saat aplikasi dijalankan tanpa konfigurasi Firebase, aplikasi tetap berjalan dan mencetak:

```text
Telemetry: Firebase tidak aktif: PlatformException(Exception, java.lang.Exception:
Failed to load FirebaseOptions from resource. Check that you have defined values.xml correctly.)
```

Ini adalah perilaku yang disengaja: telemetry menjadi no-op dan aplikasi tidak crash. Setelah Firebase dikonfigurasi, status berubah menjadi aktif.

Tidak ada `FATAL EXCEPTION` dari aplikasi pada logcat selama pengujian release.

---

## 5. Crashlytics dan Analytics

### 5.1 Implementasi

Dependensi:

```yaml
firebase_core: ^5.2.0
firebase_analytics: ^13.1.0
firebase_crashlytics: ^6.1.0
```

Penanganan error setelah `Firebase.initializeApp()`:

```dart
FlutterError.onError = (details) {
  unawaited(
    instance.recordError(
      details.exception,
      details.stack ?? StackTrace.current,
      fatal: true,
    ),
  );
  FlutterError.presentError(details);
};

PlatformDispatcher.instance.onError = (error, stack) {
  unawaited(instance.recordError(error, stack, fatal: true));
  return true;
};
```

Inisialisasi bersifat opsional dan tidak memblokir aplikasi bila Firebase belum dikonfigurasi.

### 5.2 Kamus event

| Event | Parameter | Arti | Data sensitif |
|---|---|---|---|
| `note_created` | `screen_name: notes_home` | Pengguna berhasil menyimpan catatan | Tidak ada judul/isi catatan |
| `note_deleted` | `screen_name: notes_home` | Pengguna berhasil menghapus catatan | Tidak ada ID/judul/isi catatan |

Parameter sengaja hanya berisi nama layar. Judul, isi catatan, ID database, email, token, dan API key tidak dikirim.

Event yang dipilih adalah penggunaan fitur inti (`note_created`/`note_deleted`), bukan `beta_feedback_sent`, karena aplikasi belum memiliki formulir umpan balik di dalam aplikasi. Umpan balik tester tetap dikumpulkan melalui kanal tester dan tidak dikirim otomatis ke Analytics.

### 5.3 Verifikasi dashboard

**Belum dilakukan.** Tidak ada project Firebase, `google-services.json`, atau kredensial yang tersedia, sehingga dashboard Crashlytics/Analytics tidak dapat dibuka. Sesuai instruksi, tidak ada tangkapan layar dashboard palsu.

Langkah yang harus diselesaikan saat akses tersedia:

1. Buat project Firebase Android dengan package `com.codelab.notes_app`.
2. Jalankan `flutterfire configure --project=<project-id> --platforms=android`.
3. Pastikan `android/app/google-services.json` ada dan plugin Google Services diterapkan oleh FlutterFire.
4. Build ulang dengan versi/build number baru.
5. Jalankan build uji, buat catatan, lalu periksa event `note_created` di Realtime Analytics/DebugView.
6. Kirim satu error non-fatal buatan dan satu fatal crash **hanya di perangkat uji**.
7. Periksa versi aplikasi, perangkat, stack trace, dan pastikan tidak ada data pribadi di laporan.

Alternatif CI tanpa `google-services.json`: isi opsi Firebase melalui `--dart-define`:

```bash
flutter build appbundle --release \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=...
```

Nilai ini bukan rahasia yang kuat, tetapi tetap jangan menaruhnya di repository atau log publik.

---

## 6. Temuan dan tindak lanjut

### F-01 – Overflow empty state pada perangkat uji (diperbaiki)

| Item | Keterangan |
|---|---|
| Versi | `1.0.1+2` |
| Perangkat | Pixel 9 AVD, Android 17, 1080 × 2424 |
| Langkah reproduksi | Jalankan integration test atau buka aplikasi tanpa catatan |
| Hasil diharapkan | Empty state tampil utuh |
| Hasil aktual | `A RenderFlex overflowed by 19 pixels on the bottom` pada `empty_state_widget.dart:55` |
| Dampak | Teks/ilustrasi bawah terpotong pada layar pendek atau font besar |
| Keputusan | **Tahan** kandidat `+2`; perbaiki sebelum distribusi |
| Perbaikan | Bungkus konten dengan `SingleChildScrollView` dan `mainAxisSize.min` |
| Verifikasi | `flutter test` 51 lulus; integration test `+3` lulus; screenshot release tanpa overflow |

Ini contoh nyata mengapa build yang sukses belum tentu layak rilis: masalah hanya muncul saat dijalankan di perangkat dengan ukuran layar berbeda.

### F-02 – Firebase belum terkonfigurasi (terbuka)

| Item | Keterangan |
|---|---|
| Dampak | Tidak ada data Crashlytics/Analytics; dashboard belum terverifikasi |
| Keputusan | Tahan klaim monitoring dan perluasan beta |
| Tindak lanjut | Selesaikan langkah pada bagian 5.3, lalu ulangi verifikasi |

### F-03 – Release masih debug signing (template siap, keystore belum)

| Item | Keterangan |
|---|---|
| Dampak | Tidak layak untuk Play Store; kunci dapat disalahgunakan |
| Keputusan | Tahan rilis publik |
| Status | Template `key.properties.example`, `signingConfigs.release` kondisional, dan dukungan secrets CI sudah ditambahkan |
| Tindak lanjut | Buat keystore produksi, isi GitHub Actions secrets, build ulang, lalu verifikasi dengan `apksigner` agar certificate DN bukan `CN=Android Debug` |

### F-04 – Belum ada tester eksternal (terbuka)

| Item | Keterangan |
|---|---|
| Dampak | Belum ada umpan balik pengguna nyata dan belum ada bukti opt-in/internal testing |
| Keputusan | Belum memperluas distribusi |
| Tindak lanjut | Undang tester melalui Internal testing atau Firebase App Distribution, catat versi, perangkat, dan temuan |

### F-05 – Ukuran AAB/APK besar (dipantau)

| Item | Keterangan |
|---|---|
| Dampak | Unduhan lebih besar; perlu dipantau untuk tester dengan kuota terbatas |
| Catatan | Kenaikan terutama dari dependensi Firebase dan native library |
| Tindak lanjut | Evaluasi split per ABI, R8/resource shrinking, dan audit dependensi pada rilis berikutnya |

---

## 7. Bukti yang diperlukan sebelum memperluas beta

1. Commit dan tag kandidat final, plus hash AAB yang cocok.
2. CI sukses pada commit yang sama.
3. AAB terpasang dan alur utama lulus di minimal satu perangkat fisik/emulator per varian layar.
4. Crashlytics menerima error uji dengan versi dan stack trace yang benar.
5. Event `note_created`/`note_deleted` terlihat di Analytics tanpa data sensitif.
6. Release signing bukan debug key.
7. Daftar tester, versi build, dan kanal umpan balik tercatat.
8. Tidak ada crash-free regression atau blocker pada alur utama.

---

## 8. Data yang tidak dikirim ke monitoring

- Judul dan isi catatan.
- ID database catatan.
- Email, nomor telepon, NIK, alamat, atau identifier pribadi.
- API key Gemini, token, cookie, header otorisasi.
- URL privat, payload request/response AI, dan isi formulir.
- Screenshot/log yang belum disamarkan.

Event hanya mengirim nama event dan `screen_name`. Untuk analisis AI, log harus disamarkan lebih dahulu.

---

## 9. Penggunaan AI dan verifikasi

AI digunakan untuk:

- Membaca struktur project Week 10–13 dan menyesuaikan modul Week 14.
- Menyusun lapisan telemetry opsional agar build/test tetap berjalan tanpa Firebase.
- Menganalisis kegagalan integration test dan mengusulkan perbaikan overflow.
- Membantu menyusun laporan dan daftar langkah verifikasi.

Konteks log yang diberikan ke AI **disamarkan**:

```text
A RenderFlex overflowed by 19 pixels on the bottom.
Column: .../lib/features/notes/presentation/widgets/empty_state_widget.dart:55:20
constraints: BoxConstraints(0.0<=w<=331.4, 0.0<=h<=213.0)
```

Tidak ada API key, email, ID pengguna, URL privat, atau isi catatan yang dikirim ke AI. Nama package dan path proyek tetap ada karena diperlukan untuk analisis, tetapi bukan data pribadi.

Cara memverifikasi saran AI:

1. Baca kode sumber dan cocokkan stack trace dengan baris yang disebut.
2. Terapkan perbaikan minimal, lalu jalankan `dart format`, `flutter analyze`, dan `flutter test`.
3. Jalankan integration test di emulator.
4. Instal APK release dan periksa tampilan secara visual.
5. Periksa logcat untuk memastikan tidak ada exception baru.
6. Jangan menerima klaim AI tanpa bukti dari kode, test, atau perangkat.

---

## 10. Refleksi

### Bukti apa yang diperlukan sebelum memperluas distribusi beta?

Commit/tag yang dapat ditelusuri, AAB dengan hash, CI sukses pada commit tersebut, hasil uji alur utama di perangkat, konfigurasi Crashlytics/Analytics yang terbukti menerima data, release signing yang benar, serta daftar tester dan kanal umpan balik. Tanpa bukti ini, perluasan hanya menambah risiko dan kebisingan laporan.

### Bagaimana memutuskan menahan atau melanjutkan rilis?

Saya menahan perluasan ketika ada masalah yang berdampak pada alur utama atau kepercayaan pengguna. Pada kandidat `+2`, overflow ditemukan sebelum distribusi sehingga build diperbaiki dan build number dinaikkan. Saya juga menahan klaim monitoring karena Firebase belum terhubung, dan menahan rilis publik karena signing masih debug. Rilis dilanjutkan hanya untuk pengujian internal teknis yang buktinya dapat diverifikasi.

### Data apa yang tidak perlu dikirim ke layanan monitoring?

Isi catatan, judul, ID database, identitas pengguna, kredensial, token, API key, URL privat, payload AI, dan isi formulir. Monitoring hanya perlu sinyal minimal seperti nama event, layar, versi aplikasi, jenis perangkat, status keberhasilan, dan stack trace yang sudah bebas data sensitif.

---

## 11. Langkah berikutnya

1. Commit perubahan Week 14 dan buat tag `v1.0.1` setelah review.
2. Jalankan ulang CI pada commit final dan simpan bukti run.
3. Hubungkan project Firebase dan verifikasi Crashlytics/Analytics.
4. Buat keystore produksi dan isi secrets signing CI (template sudah tersedia di [`signing-setup.md`](signing-setup.md)).
5. Distribusikan ke Internal testing atau Firebase App Distribution dengan tester terbatas.
6. Kumpulkan laporan tester, triage crash, dan putuskan perluasan berikutnya berdasarkan bukti.
