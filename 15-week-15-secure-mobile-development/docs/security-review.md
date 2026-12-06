# Security Review – Notes App (Week 10)

Nama : Vanesa Mardiana Putri
NIM : 244107020129
Kelas : TI-3G

Tanggal pemeriksaan : 6 Desember 2026
Aplikasi : Notes App (`com.codelab.notes_app`), versi `1.0.1+3`
Basis : project Week 10 + hardening Week 15
Metode : review statis (kode, manifest, dependensi) + uji dinamis pada emulator Android milik sendiri + unit test.

> Catatan kejujuran: setiap temuan di bawah diverifikasi pada kode versi saat ini. Temuan yang belum diperbaiki ditandai **Diterima/Terbuka**, bukan diklaim selesai. Nilai rahasia dan data pribadi tidak ditulis di laporan ini.

---

## 1. Ringkasan

| ID | Temuan | Severity | OWASP | Status |
|---|---|---|---|---|
| SEC-001 | API key Gemini dikirim pada query string URL | Tinggi | M1, M5 | **Diperbaiki** |
| SEC-002 | Manifest release tidak mematikan backup/cleartext dan tanpa network security config | Tinggi | M5, M8 | **Diperbaiki** |
| SEC-003 | "Tes Koneksi" menyimpan API key sebelum tervalidasi | Sedang | M1 | **Diperbaiki** |
| SEC-004 | Tidak ada redaksi terpusat untuk log/error/crash | Sedang | M6, M9 | **Diperbaiki** |
| SEC-005 | `FlutterSecureStorage` tanpa opsi EncryptedSharedPreferences eksplisit | Sedang | M9 | **Diperbaiki** |
| SEC-006 | Catatan tersimpan plaintext di SQLite app-private | Sedang | M9 | **Diterima** (R-01) |
| SEC-007 | Certificate pinning belum diterapkan | Sedang | M5 | **Diterima bersyarat** (R-04) |
| SEC-008 | Release masih ditandatangani debug key | Tinggi | M8 | **Terbuka** (R-05) |
| SEC-009 | `google-services.json` Week 6 ter-track di repo | Rendah–Sedang | M1, M2 | **Observasi** (R-07) |
| SEC-010 | Clipboard/screenshot layar chat tidak dibatasi | Rendah | M6 | **Diterima** (R-06) |
| SEC-011 | Higiene secrets belum terpusat di `.gitignore` project | Rendah | M1, M2 | **Diperbaiki** |

Jumlah perbaikan nyata pada kode/konfigurasi: **6** (SEC-001 s.d. SEC-005 dan SEC-011), ditambah 9 test keamanan baru.

---

## 2. Temuan rinci

### SEC-001 – API key Gemini pada query string URL

| Field | Isi |
|---|---|
| Kategori | M1 Improper Credential Usage, M5 Insecure Communication |
| Lokasi | `10-week-10-ai-feature-integration/lib/ai/ai_service.dart` |
| Bukti sebelum | `final uri = Uri.parse('$_apiUrl?key=$apiKey');` lalu `POST` ke `uri`. |
| Mengapa berbahaya | URL dapat tercatat di log HTTP, proxy, riwayat jaringan, error report, atau crash log. Satu kebocoran = key dapat dipakai pihak lain. |
| Dampak | Penyalahgunaan kuota/biaya Gemini dan potensi akses ke data yang diproses. |
| Kemungkinan | Sedang (tergantung logging/proxy). |
| Mitigasi | Key dikirim pada header `x-goog-api-key`; URL tidak lagi memuat rahasia. |
| Bukti sesudah | `lib/ai/ai_service.dart:185` → `'x-goog-api-key': apiKey`; URL hanya `_apiUrl`. |
| Verifikasi | Test `ask mengirim API key lewat header, bukan query string` memeriksa `uri.queryParameters` tidak memuat `key` dan header berisi key. |
| Status | **Diperbaiki** |

### SEC-002 – Konfigurasi Android release lemah

| Field | Isi |
|---|---|
| Kategori | M5 Insecure Communication, M8 Security Misconfiguration |
| Lokasi | `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/xml/network_security_config.xml` |
| Bukti sebelum | Manifest tidak menetapkan `allowBackup`, `usesCleartextTraffic`, atau `networkSecurityConfig`. `INTERNET` hanya ada di manifest debug/profile. |
| Mengapa berbahaya | Backup dapat menyalin data aplikasi; cleartext HTTP dapat dipakai bila ada endpoint salah konfigurasi; tanpa config, CA yang tidak tepercaya lebih mudah diterima. |
| Dampak | Kebocoran data lokal melalui backup dan risiko MITM. |
| Mitigasi | `allowBackup=false`, `fullBackupContent=false`, `usesCleartextTraffic=false`, `networkSecurityConfig`, dan `INTERNET` di manifest utama. Network config menolak cleartext dan hanya mempercayai CA sistem. |
| Bukti sesudah | `AndroidManifest.xml:5,10,12,13`; file `res/xml/network_security_config.xml`. |
| Verifikasi | `docs/evidence/apk-manifest.txt` dari `aapt2 dump xmltree` pada APK release menunjukkan atribut aktif dan `debuggable` tidak muncul. |
| Status | **Diperbaiki** |

### SEC-003 – "Tes Koneksi" menyimpan key sebelum valid

| Field | Isi |
|---|---|
| Kategori | M1 Improper Credential Usage |
| Lokasi | `lib/features/chat_screen.dart` |
| Bukti sebelum | `await aiService.saveApiKey(key); await aiService.ask('Halo');` — key disimpan lebih dulu, lalu diuji. |
| Mengapa berbahaya | Key yang salah/typo tetap tersimpan dan dipakai pada percobaan berikutnya; pengguna mengira belum tersimpan. |
| Dampak | Key tidak valid tersimpan, error berulang, dan potensi menyimpan key milik orang lain yang ditempel sementara. |
| Mitigasi | Tambah `AiService.testApiKey()` yang memakai key sementara tanpa menulis ke storage. Tombol "Simpan" tetap satu-satunya jalur penyimpanan. |
| Bukti sesudah | `lib/ai/ai_service.dart:131`; `lib/features/chat_screen.dart:238`. |
| Verifikasi | Test `testApiKey memakai key sementara tanpa menyimpannya` (`verifyNever` pada `storage.write`). |
| Status | **Diperbaiki** |

### SEC-004 – Tidak ada redaksi log/error/crash

| Field | Isi |
|---|---|
| Kategori | M6 Inadequate Privacy Controls, M9 Insecure Data Storage |
| Lokasi | `lib/core/telemetry/telemetry.dart`, `lib/ai/ai_service.dart` |
| Bukti sebelum | `debugPrint('... ($error).')` dan `recordError(error, ...)` mengirim `toString()` apa adanya. Pesan error AI juga memakai `$e` mentah. |
| Mengapa berbahaya | Exception/URL/payload dapat memuat token, email, NIK, atau nomor telepon yang lalu masuk ke log perangkat atau Crashlytics. |
| Dampak | Kebocoran data pribadi melalui saluran yang sering diabaikan. |
| Mitigasi | Helper `redactSensitive()` menyamarkan Google API key, bearer/JWT, pasangan `key=value` sensitif, email, NIK, dan telepon. Dipakai sebelum `debugPrint`, sebelum `recordError`, dan pada pesan error AI. |
| Bukti sesudah | `lib/core/security/redaction.dart`; `telemetry.dart:57,71,75`; `ai_service.dart:237,243`. |
| Verifikasi | 6 test di `test/security/redaction_test.dart`; `docs/evidence/logcat-redaction.txt` menunjukkan key uji tidak muncul di log aplikasi. |
| Status | **Diperbaiki** |

### SEC-005 – Opsi secure storage Android tidak eksplisit

| Field | Isi |
|---|---|
| Kategori | M9 Insecure Data Storage |
| Lokasi | `lib/ai/ai_service.dart` |
| Bukti sebelum | `const FlutterSecureStorage()` tanpa opsi platform. |
| Mengapa berbahaya | Perilaku enkripsi bergantung default plugin/versi; tanpa opsi eksplisit, konfigurasi bisa berubah saat upgrade dan tidak terdokumentasi. |
| Mitigasi | Inisialisasi eksplisit `AndroidOptions(encryptedSharedPreferences: true)`. |
| Bukti sesudah | `lib/ai/ai_service.dart:36`. |
| Verifikasi | `docs/evidence/secure-storage-demo.txt`: nilai dan nama key tersimpan sebagai ciphertext di `FlutterSecureStorage.xml`; key uji **tidak** muncul plaintext (`grep -c` = 0). |
| Status | **Diperbaiki** |

### SEC-006 – Catatan plaintext di SQLite

| Field | Isi |
|---|---|
| Kategori | M9 Insecure Data Storage |
| Lokasi | `lib/features/notes/data/app_database.dart`, `sqlite_notes_repository.dart` |
| Bukti | `docs/evidence/data-at-rest-demo.txt` → `1|Catatan beta 1.0.1|` terbaca dari `databases/notes.db` pada build debug. |
| Dampak | Pada perangkat root/backup yang tidak terlindungi, isi catatan dapat dibaca. |
| Keputusan | **Diterima** untuk tahap ini: data berada di sandbox aplikasi, `allowBackup=false`, dan tidak disinkronkan ke server. Enkripsi database (SQLCipher) dipertimbangkan untuk rilis berikutnya. Lihat R-01. |
| Status | **Diterima (terdokumentasi)** |

### SEC-007 – Certificate pinning belum ada

| Field | Isi |
|---|---|
| Kategori | M5 Insecure Communication |
| Bukti | Tidak ada `SecurityContext`/pin pada `AiService`; hanya TLS + network security config. |
| Dampak | MITM dengan CA yang dipercaya sistem masih mungkin bila perangkat memiliki CA berbahaya. |
| Keputusan | **Diterima bersyarat** sampai tersedia rencana rotasi pin, backup pin, dan prosedur pemantauan. Lihat R-04. |
| Status | **Diterima bersyarat** |

### SEC-008 – Release debug signing

| Field | Isi |
|---|---|
| Kategori | M8 Security Misconfiguration |
| Bukti | Week 14: APK release memakai certificate `CN=Android Debug`; keystore produksi belum dibuat. |
| Dampak | Tidak layak untuk distribusi publik; kunci debug dapat disalahgunakan. |
| Keputusan | **Terbuka**; template `key.properties.example` dan dukungan CI sudah ada. Lihat R-05. |
| Status | **Terbuka** |

### SEC-009 – `google-services.json` Week 6 ter-track

| Field | Isi |
|---|---|
| Kategori | M1/M2 (observasi di luar scope aplikasi Week 10) |
| Bukti | `docs/evidence/secret-scan.txt`: `06-week-6-authentication-security-fcm/android/app/google-services.json` memuat Firebase API key. |
| Dampak | Firebase API key bukan rahasia server, tetapi dapat disalahgunakan bila tidak dibatasi (API restrictions / App Check). |
| Rekomendasi | Batasi key pada Google Cloud Console, pertimbangkan App Check, dan jangan menambah kredensial baru ke repo. |
| Status | **Observasi** (R-07) |

### SEC-010 – Clipboard dan screenshot

| Field | Isi |
|---|---|
| Kategori | M6 Inadequate Privacy Controls |
| Bukti | `Clipboard.setData` pada aksi pengguna; tidak ada `FLAG_SECURE`. |
| Dampak | Respons AI yang disalin dapat dibaca aplikasi lain; screenshot dapat memuat isi catatan. |
| Keputusan | **Diterima** karena aksi copy bersifat eksplisit pengguna dan data bukan kredensial. Lihat R-06. |
| Status | **Diterima** |

### SEC-011 – Higiene secrets belum terpusat

| Field | Isi |
|---|---|
| Kategori | M1 Improper Credential Usage, M2 Supply Chain |
| Lokasi | `.gitignore` project Week 10 |
| Bukti sebelum | `key.properties` dan `*.jks` hanya diabaikan oleh `android/.gitignore`; `.env` dan `google-services.json` belum tercakup. |
| Mengapa berbahaya | File konfigurasi lokal atau kredensial dapat ikut ter-commit tanpa sengaja saat pengembangan. |
| Mitigasi | Menambahkan `.env`, `.env.*`, `key.properties`, `*.jks`, `*.keystore`, dan `google-services.json` ke `.gitignore` project (defense in depth). |
| Verifikasi | `docs/evidence/secret-scan.txt`: `git check-ignore` menunjukkan `key.properties` dan `*.jks` diabaikan; pemindaian riwayat tidak menemukan key Gemini nyata. |
| Status | **Diperbaiki** |

---

## 3. Pemeriksaan yang dijalankan

```text
flutter analyze --fatal-infos      → No issues found!
flutter test                       → 60 test lulus
flutter build apk --release \
  --obfuscate \
  --split-debug-info=build/symbols → Berhasil (47 MB)
aapt2 dump xmltree ...             → allowBackup=false, usesCleartextTraffic=false,
                                     networkSecurityConfig aktif, INTERNET ada, debuggable tidak ada
run-as ... cat shared_prefs/...    → nilai key uji terenkripsi, bukan plaintext
adb logcat | grep <key-uji>        → 0 (tidak ada di log aplikasi)
```

Bukti lengkap ada di `docs/evidence/`:

| File | Isi |
|---|---|
| `analyze.log` | Hasil `flutter analyze --fatal-infos` |
| `test.log` | Hasil `flutter test` (60 lulus) |
| `release-build.txt` | Build release + SHA-256 + daftar simbol |
| `apk-manifest.txt` | Atribut keamanan manifest pada APK release |
| `sensitive-grep.txt` | Pencarian indikasi nilai sensitif di `lib/` (false positive dijelaskan) |
| `secret-scan.txt` | File sensitif ter-track dan pemindaian riwayat Git (nilai disamarkan) |
| `secure-storage-demo.txt` | Inventaris storage dan isi secure storage |
| `data-at-rest-demo.txt` | Bukti SQLite plaintext + hasil `grep` key uji |
| `logcat-redaction.txt` | Key uji tidak muncul di log aplikasi |

---

## 4. False positive dan hal yang tidak dimasukkan

- `grep -RIn -E "(api[_-]?key|secret|password|token)" lib` menemukan **nama konstanta/parameter dan teks komentar**, bukan nilai rahasia. Tidak ada key nyata yang tertanam.
- `hintText: 'AIzaSy...'` pada form adalah contoh format, bukan kredensial.
- Pemindaian riwayat Git hanya mencari pola Google API key. Pola rahasia lain (mis. private key, token acak) tidak dipindai menyeluruh; ini keterbatasan.
- Analisis dinamis terbatas pada emulator; tidak diuji pada perangkat fisik atau perangkat yang di-root.

---

## 5. Rekomendasi berikutnya

1. Buat keystore produksi dan tanda tangani ulang release (R-05).
2. Terapkan certificate pinning setelah rencana rotasi siap (R-04).
3. Evaluasi SQLCipher untuk catatan bila data dianggap lebih sensitif (R-01).
4. Tambahkan audit dependensi otomatis (`flutter pub outdated` + Dependabot/OSV) ke CI.
5. Batasi Firebase API key Week 6 dan pertimbangkan App Check (R-07).
6. Pertimbangkan `FLAG_SECURE` untuk layar chat/pengaturan bila kebijakan privasi menuntut.
