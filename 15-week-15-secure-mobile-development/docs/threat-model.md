# Threat Model – Notes App (Week 10)

Nama : Vanesa Mardiana Putri
NIM : 244107020129
Kelas : TI-3G

Aplikasi : Notes App (`com.codelab.notes_app`), Flutter + Riverpod + SQLite + Gemini API.
Metode : empat pertanyaan threat modeling (aset → aktor → jalur serangan → kontrol), dipetakan ke OWASP Mobile Top 10 (2024).

---

## 1. Empat pertanyaan dasar

1. **Apa yang dilindungi?**
   - API key Gemini (kredensial bernilai, berbiaya).
   - Isi dan judul catatan pengguna (bisa memuat data akademik/pribadi).
   - Riwayat percakapan AI yang sedang tampil di layar.
   - Integritas aplikasi dan reputasi institusi.
2. **Siapa yang berpotensi menyalahgunakan?**
   - Penyerang dengan akses fisik ke perangkat yang tidak terkunci/ter-root.
   - Penyerang di jaringan publik (Wi-Fi kampus/kafe) yang mencoba MITM.
   - Malware/perangkat lunak lain di perangkat yang membaca backup atau file aplikasi.
   - Pihak yang membongkar APK untuk mencari kredensial atau logika.
3. **Bagaimana jalur serangannya?**
   - Penyimpanan lokal (`SharedPreferences`, file, SQLite, backup).
   - Jaringan (HTTP, TLS lemah, sertifikat palsu, URL berisi rahasia).
   - Log, Crashlytics, clipboard, screenshot, notifikasi.
   - Build dan rantai pasok (dependensi usang, signing debug, tanpa obfuscation).
   - API (otorisasi hilang, validasi input hanya di klien).
4. **Kontrol apa yang tersedia?**
   - Secure storage OS (Keystore/Keychain) untuk API key.
   - HTTPS/TLS + network security config.
   - Redaksi log dan minimisasi data ke telemetry.
   - Obfuscation + split debug info.
   - Validasi input dan sanitasi data pribadi sebelum dikirim ke AI.
   - (Rencana) otorisasi server dan certificate pinning.

---

## 2. Aset, ancaman, kontrol, dan risiko awal

Skala: **L** = likelihood (Rendah/Sedang/Tinggi), **I** = impact (Rendah/Sedang/Tinggi). Risiko awal = kombinasi L×I.

| ID | Aset | Ancaman | Kontrol yang sudah ada | Kontrol yang ditambahkan Week 15 | L | I | Risiko awal | OWASP |
|---|---|---|---|---|---|---|---|---|
| A1 | API key Gemini | Key bocor lewat URL, log, atau binary | Disimpan di `FlutterSecureStorage`; tidak di-hardcode | Key dikirim via header, bukan query; redaksi log; `testApiKey` tanpa simpan | Sedang | Tinggi | **Tinggi** | M1, M5, M9 |
| A2 | Isi/judul catatan | Dibaca malware, backup, atau perangkat hilang | Sandbox aplikasi; tidak dikirim ke Analytics | `allowBackup=false`; data minimisasi telemetry | Sedang | Sedang | **Sedang** | M6, M9 |
| A3 | Riwayat chat AI di layar | Terlihat lewat screenshot/recents; tersalin ke clipboard | Tidak ada logging isi chat; copy hanya atas aksi pengguna | Redaksi error; tidak menambah log payload | Sedang | Rendah | **Rendah–Sedang** | M6 |
| A4 | Lalu lintas API | MITM dengan sertifikat palsu atau HTTP | HTTPS endpoint Gemini | `usesCleartextTraffic=false`; network security config hanya CA sistem | Sedang | Tinggi | **Tinggi** | M5 |
| A5 | Integritas APK rilis | Reverse engineering, modifikasi, kredensial tersembunyi | Belum ada obfuscation | Build `--obfuscate --split-debug-info`; simbol disimpan | Sedang | Sedang | **Sedang** | M7, M8 |
| A6 | Dependensi | Paket usang/tidak terpelihara membawa kerentanan | `pubspec.lock` terkunci | Audit `flutter pub outdated`; keputusan dicatat | Sedang | Sedang | **Sedang** | M2 |
| A7 | Konfigurasi Android | Backup terbuka, cleartext, komponen exported | Hanya `MainActivity` exported (perlu) | `allowBackup=false`, `usesCleartextTraffic=false`, network config | Rendah | Tinggi | **Sedang** | M8 |
| A8 | Kredensial build/signing | APK ditandatangani debug key lalu didistribusikan | Template `key.properties` + fallback debug (Week 14) | Tetap debug key; dicatat sebagai risiko sisa | Sedang | Tinggi | **Tinggi** | M8 |
| A9 | Data pribadi di input AI | NIK/telepon/email terkirim ke pihak ketiga | `sanitizeInput()` menyamarkan NIK, telepon, email | Redaksi tambahan pada pesan error | Sedang | Sedang | **Sedang** | M4, M6 |
| A10 | Rahasia di repositori | Token/keystore ter-commit | `key.properties`/`*.jks` di `.gitignore` | Pemindaian riwayat Git; observasi `google-services.json` Week 6 | Rendah | Tinggi | **Sedang** | M1, M2 |

---

## 3. Alur data ringkas

```text
Pengguna
  │ mengetik pertanyaan
  ▼
ChatScreen ──► ChatNotifier ──► AiService
                                   │  sanitizeInput()  (NIK/telepon/email)
                                   │  baca API key dari FlutterSecureStorage
                                   ▼
                       HTTPS POST (header x-goog-api-key)
                                   │
                                   ▼
                          Gemini API (pihak ketiga)
                                   │
                                   ▼
                    respons → ChatScreen → SQLite (jika disimpan)

Telemetry: hanya nama event + screen_name; error diredaksi.
```

**Batas kepercayaan (trust boundaries):**

1. Perangkat pengguna ↔ aplikasi (sandbox OS).
2. Aplikasi ↔ jaringan publik (TLS).
3. Aplikasi ↔ Gemini API (pihak ketiga).
4. Aplikasi ↔ layanan telemetry (Firebase).
5. Build lokal/CI ↔ artefak rilis (signing & obfuscation).

---

## 4. Prioritas penanganan

1. **Tinggi:** A1 (API key di URL/log), A4 (cleartext/MITM), A8 (debug signing).
2. **Sedang:** A2 (backup), A5 (obfuscation), A6 (dependensi), A7 (konfigurasi), A9 (PII ke AI), A10 (rahasia repo).
3. **Rendah:** A3 (screenshot/clipboard).

A1, A4, A7, dan A9 ditangani pada Week 15. A2 sebagian ditangani (`allowBackup=false`) tetapi penyimpanan SQLite tetap plaintext (risiko diterima). A8 menjadi risiko sisa yang harus ditutup sebelum rilis publik.

---

## 5. Yang sengaja tidak dilakukan

- **Certificate pinning** belum diterapkan karena belum ada rencana rotasi pin dan backup pin. Pinning yang salah dapat memutus seluruh pengguna. Lihat R-04.
- **Enkripsi database catatan (SQLCipher)** belum diterapkan; dinilai tidak proporsional untuk data catatan lokal tanpa sinkronisasi server pada tahap ini. Lihat R-01.
- **FLAG_SECURE** belum dipasang global agar screenshot untuk dokumentasi tetap mungkin; layar sensitif (pengaturan API key) memakai input `obscureText`. Lihat R-06.
