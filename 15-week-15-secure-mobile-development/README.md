# Week 15 – Secure Mobile Development

Nama : Vanesa Mardiana Putri
NIM : 244107020129
Kelas : TI-3G
Absen : 25

## Ringkasan

Praktikum Week 15 melakukan **security review dan hardening** pada aplikasi final project dari Week 10 (`10-week-10-ai-feature-integration`), yaitu **Notes App** dengan AI Assistant (Google Gemini). Fokusnya bukan menambah fitur, tetapi memastikan keputusan keamanan terlihat pada kode, konfigurasi, pengujian, dan dokumentasi.

Ruang lingkup:

- Aplikasi Flutter `notes_app` (`com.codelab.notes_app`) versi `1.0.1+3`.
- Penyimpanan lokal (FlutterSecureStorage dan SQLite).
- Komunikasi ke Gemini API.
- Konfigurasi Android release.
- Dependensi dan higiene repositori.

Yang benar-benar dilakukan pada minggu ini:

1. Memetakan aset, ancaman, dan kontrol ke OWASP Mobile Top 10 (2024) pada `docs/threat-model.md`.
2. Memindahkan API key Gemini dari **query string URL** ke **header `x-goog-api-key`**.
3. Menambahkan **redaksi log/error** terpusat untuk token, API key, email, NIK, dan nomor telepon.
4. Mengubah alur "Tes Koneksi" agar **tidak menyimpan key yang belum tervalidasi**.
5. Mengaktifkan opsi **EncryptedSharedPreferences** pada `FlutterSecureStorage`.
6. Mengeraskan manifest Android release: `allowBackup=false`, `usesCleartextTraffic=false`, `networkSecurityConfig`, dan permission `INTERNET` yang benar.
7. Menambahkan **network security config** yang menolak cleartext dan hanya mempercayai CA sistem.
8. Menambah **9 unit test keamanan** (redaksi + header + alur key sementara).
9. Membangun APK release dengan obfuscation + split debug info dan memverifikasi manifest hasil build.
10. Menjalankan demo storage pada emulator Android milik sendiri (data uji sintetis) dan menghapusnya setelah demo.
11. Memperkuat higiene secrets di `.gitignore` dan memindai riwayat Git untuk key yang tidak sengaja ter-commit.
12. Menulis refleksi yang menjawab empat pertanyaan modul pada `docs/reflection.md`.

Hasil pemeriksaan terakhir:

| Pemeriksaan | Hasil |
|---|---|
| `dart format lib test integration_test` | 0 perubahan setelah format |
| `flutter analyze --fatal-infos` | **No issues found!** |
| `flutter test` | **60 test lulus** (sebelumnya 51) |
| `flutter build apk --release --obfuscate --split-debug-info=build/symbols` | **Berhasil**, 47 MB |
| Verifikasi manifest APK release | `allowBackup=false`, `usesCleartextTraffic=false`, `networkSecurityConfig` aktif, `INTERNET` ada |
| Demo secure storage | Nilai key uji **tidak muncul plaintext**; key name ikut terenkripsi |
| Logcat | Key uji **tidak muncul** pada log aplikasi |

## Struktur folder

```text
15-week-15-secure-mobile-development/
├── README.md
├── docs/
│   ├── threat-model.md          # Aset, ancaman, kontrol, risiko awal
│   ├── security-review.md       # Temuan, bukti, dampak, mitigasi, status
│   ├── risk-register.md         # Risiko sisa dan keputusan menerima risiko
│   ├── reflection.md            # Jawaban refleksi (4 pertanyaan modul)
│   ├── ai-log.md                # Prompt AI, verifikasi, koreksi
│   └── evidence/
│       ├── analyze.log
│       ├── test.log
│       ├── release-build.txt
│       ├── apk-manifest.txt
│       ├── sensitive-grep.txt
│       ├── secret-scan.txt
│       ├── secure-storage-demo.txt
│       ├── data-at-rest-demo.txt
│       └── logcat-redaction.txt
└── screenshots/
    ├── 01-release-home.png
    ├── 02-ai-assistant.png
    ├── 03-api-key-settings.png
    └── 04-api-key-saved.png
```

## Hardening pada project Week 10

| File | Perubahan | Tujuan |
|---|---|---|
| `lib/core/security/redaction.dart` | Baru: `redactSensitive()` | Menyamarkan API key, bearer/JWT, key-value sensitif, email, NIK, telepon |
| `lib/ai/ai_service.dart` | API key lewat header `x-goog-api-key`; `testApiKey()`; redaksi pesan error; `AndroidOptions(encryptedSharedPreferences: true)` | M1, M5, M9 |
| `lib/core/telemetry/telemetry.dart` | Redaksi sebelum `debugPrint` dan Crashlytics | M6, M9 |
| `lib/features/chat_screen.dart` | "Tes Koneksi" memakai `testApiKey()` tanpa menyimpan | M1 |
| `android/app/src/main/AndroidManifest.xml` | `allowBackup=false`, `fullBackupContent=false`, `usesCleartextTraffic=false`, `networkSecurityConfig`, `INTERNET` | M8, M5 |
| `android/app/src/main/res/xml/network_security_config.xml` | Baru: tolak cleartext, hanya CA sistem | M5 |
| `.gitignore` | Abaikan `.env`, `key.properties`, `*.jks`, `*.keystore`, `google-services.json` | M1, M2 |
| `test/security/redaction_test.dart` | Baru: 6 test redaksi | Verifikasi |
| `test/ai_service_test.dart` | +3 test header/key sementara | Verifikasi |

## Cara mereproduksi

```bash
cd 10-week-10-ai-feature-integration
flutter pub get
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze --fatal-infos
flutter test

flutter build apk --release \
  --obfuscate \
  --split-debug-info=build/symbols

# Verifikasi manifest release
AAPT=$(find "$HOME/Library/Android/sdk/build-tools" -name aapt2 | sort | tail -1)
"$AAPT" dump xmltree build/app/outputs/flutter-apk/app-release.apk \
  --file AndroidManifest.xml | grep -E \
  "allowBackup|usesCleartextTraffic|networkSecurityConfig|INTERNET|debuggable"
```

Demo storage (hanya pada aplikasi dan emulator sendiri):

```bash
adb shell run-as com.codelab.notes_app ls -R .
adb shell run-as com.codelab.notes_app cat shared_prefs/FlutterSecureStorage.xml
adb shell run-as com.codelab.notes_app cat shared_prefs/FlutterSecureKeyStorage.xml
```

## Batasan yang jujur

- **Certificate pinning belum diterapkan.** Pinning tanpa rencana rotasi berisiko memutus seluruh pengguna saat sertifikat berganti. Keputusan dan syaratnya dicatat di `docs/risk-register.md` (R-04).
- **Catatan tetap tersimpan plaintext di SQLite app-private.** Ini risiko sisa yang diterima dengan justifikasi (R-01), bukan diklaim sudah terenkripsi.
- **Release signing masih memakai debug key** karena keystore produksi belum dibuat (lanjutan Week 14). Dicatat sebagai R-05.
- Demo storage memakai **key sintetis** (bukan kredensial nyata). Data uji dihapus dengan `adb shell pm clear com.codelab.notes_app` setelah demo.
- Pemindaian riwayat Git menemukan `06-week-6-.../google-services.json` yang memuat Firebase API key. Itu **di luar scope aplikasi Week 10**, tetapi dicatat di `docs/security-review.md` sebagai observasi.
- Tidak ada klaim bahwa aplikasi "bebas risiko". Yang disediakan adalah bukti perbaikan dan daftar risiko sisa.

## Dokumen utama

- [`docs/threat-model.md`](docs/threat-model.md)
- [`docs/security-review.md`](docs/security-review.md)
- [`docs/risk-register.md`](docs/risk-register.md)
- [`docs/reflection.md`](docs/reflection.md)
- [`docs/ai-log.md`](docs/ai-log.md)
- [`screenshots/README.md`](screenshots/README.md)
