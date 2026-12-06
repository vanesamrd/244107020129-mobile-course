# Log Penggunaan AI – Week 15

Nama : Vanesa Mardiana Putri
NIM : 244107020129
Kelas : TI-3G

## 1. Kebijakan

AI dipakai sebagai **reviewer awal** untuk menghasilkan hipotesis. Setiap temuan diverifikasi manual terhadap kode versi saat ini, diuji, lalu diputuskan sendiri. Nilai tidak ditentukan oleh banyaknya kode AI, tetapi oleh bukti verifikasi.

Tidak ada token, API key nyata, data pribadi, URL privat, atau isi catatan pengguna yang dikirim ke AI. Potongan kode yang dianalisis disamarkan dan hanya berisi struktur.

## 2. Prompt yang digunakan

```text
Peran: reviewer keamanan aplikasi mobile.
Konteks: aplikasi Flutter, autentikasi API key (Gemini), HTTP client, penyimpanan lokal,
FlutterSecureStorage, SQLite, telemetry Firebase.
Tugas: petakan potongan kode berikut ke OWASP Mobile Top 10 (2024).
Untuk setiap temuan, berikan: kategori, alasan, dampak, bukti yang perlu diperiksa,
dan langkah verifikasi. Tandai ketidakpastian. Jangan mengarang API atau perilaku paket.

Kode (disamarkan):
- AiService.ask(): membentuk URL dengan parameter key, memanggil HTTP POST.
- ChatScreen: tombol "Tes Koneksi" memanggil saveApiKey() lalu ask('Halo').
- Telemetry.recordError(): mengirim error.toString() ke Crashlytics.
- AndroidManifest: tanpa allowBackup/usesCleartextTraffic/networkSecurityConfig.
- FlutterSecureStorage(): tanpa opsi platform.
- SQLite notes: tabel notes(title, body) tanpa enkripsi.
```

## 3. Ringkasan hasil AI dan verifikasi

| # | Hipotesis AI | Kategori | Verifikasi manual | Keputusan |
|---|---|---|---|---|
| 1 | API key di query string dapat bocor lewat log/proxy | M1, M5 | Ditemukan `Uri.parse('...?key=$apiKey')` di `ai_service.dart`; dikonfirmasi pada versi saat ini | **Diterima → diperbaiki** (header `x-goog-api-key`) |
| 2 | Manifest release membuka backup dan cleartext | M5, M8 | `aapt2` pada APK lama tidak menunjukkan atribut; manifest sumber memang tidak menetapkannya | **Diterima → diperbaiki** |
| 3 | "Tes Koneksi" menyimpan key sebelum valid | M1 | Kode memang memanggil `saveApiKey()` sebelum `ask()` | **Diterima → diperbaiki** (`testApiKey`) |
| 4 | Error/telemetry dapat memuat rahasia | M6, M9 | `recordError` mengirim `toString()` mentah; `debugPrint` memakai `$error` | **Diterima → diperbaiki** (`redactSensitive`) |
| 5 | Secure storage perlu opsi eksplisit | M9 | `const FlutterSecureStorage()` tanpa `aOptions` | **Diterima → diperbaiki** |
| 6 | SQLite harus dienkripsi (SQLCipher) | M9 | Benar bahwa data plaintext, tetapi belum ada kebutuhan sinkronisasi | **Ditolak untuk sekarang** → risiko diterima R-01 |
| 7 | Certificate pinning wajib segera | M5 | Teknis benar, tetapi tanpa rencana rotasi berisiko outage | **Ditunda** → R-04 |
| 8 | Semua `google-services.json` adalah kebocoran kritis | M1, M2 | Firebase API key bukan rahasia server; perlu pembatasan, bukan rotasi darurat | **Dikoreksi** → observasi R-07 |
| 9 | Obfuscation membuat aplikasi "aman" | M7 | Obfuscation bukan enkripsi; string masih dapat diekstrak | **Ditolak** → dicatat sebagai R-09 |

## 4. Koreksi terhadap saran AI

1. **"Aktifkan certificate pinning sekarang."**
   Ditolak sebagai tindakan langsung. Pinning tanpa backup pin dan prosedur rotasi dapat membuat aplikasi tidak bisa menghubungi API saat sertifikat berganti. Yang diterapkan lebih dulu: cleartext dilarang dan hanya CA sistem dipercaya.

2. **"Enkripsi seluruh database dengan SQLCipher."**
   Ditunda. Untuk data catatan lokal yang tidak disinkronkan, biaya key management dan migrasi belum sepadan. Risiko dicatat (R-01) dan akan ditinjau bila ada sinkronisasi.

3. **"Semua API key di repo harus dirotasi segera."**
   Dikoreksi. Firebase API key di `google-services.json` bukan rahasia server; yang tepat adalah membatasi key (API restrictions/App Check). Rotasi darurat tanpa bukti penyalahgunaan justru dapat mengganggu modul lain.

4. **"Obfuscation melindungi kredensial."**
   Ditolak. Obfuscation hanya menyulitkan pembacaan simbol. Karena itu tidak ada rahasia yang ditanamkan di binary; API key tetap di secure storage.

## 5. Refactoring Challenge

Temuan berprioritas tinggi yang dipilih: **SEC-001 (API key pada query string URL)**.

**Sebelum**

```dart
final uri = Uri.parse('$_apiUrl?key=$apiKey');
final response = await _client.post(
  uri,
  headers: {'Content-Type': 'application/json'},
  body: requestBody,
);
```

**Sesudah**

```dart
final uri = Uri.parse(_apiUrl);
final response = await _client.post(
  uri,
  headers: {
    'Content-Type': 'application/json',
    'x-goog-api-key': apiKey,
  },
  body: requestBody,
);
```

**Mengapa temuan ini dipilih**

- Dampak tinggi: key bocor = biaya dan akses tidak sah.
- Perbaikan kecil dan terisolasi, tanpa mengubah alur bisnis.
- Mudah diverifikasi: cukup periksa `Uri` dan header pada test.

**Test verifikasi**

```dart
test('ask mengirim API key lewat header, bukan query string', () async {
  // ... mock storage + http client ...
  await aiService.ask('Halo');

  expect(capturedUri!.queryParameters.containsKey('key'), isFalse);
  expect(capturedUri.toString(), isNot(contains('AIzaSyFakeKey123')));
  expect(capturedHeaders?['x-goog-api-key'], 'AIzaSyFakeKey123');
});
```

**Hasil verifikasi**

- Test lulus (`flutter test`, 60 test).
- `flutter analyze --fatal-infos` bersih.
- Build release berhasil; perilaku aplikasi di emulator tidak berubah.

**Keputusan akhir**

Perbaikan diterima karena menutup jalur kebocoran tanpa menambah dependensi baru. Alternatif "menyimpan key di backend" dicatat sebagai R-03 untuk arsitektur produksi, tetapi di luar scope refactor minggu ini.

---

## 6. Checklist verifikasi AI

- [x] Temuan merujuk kode yang benar-benar ada pada versi saat ini.
- [x] False positive diperiksa (mis. `grep` hanya menemukan nama konstanta, bukan nilai).
- [x] False negative dipertimbangkan (SQLite plaintext, debug signing, `google-services.json`).
- [x] Rekomendasi dicek terhadap versi paket (`flutter_secure_storage 9.2.2`, `http`).
- [x] Perbaikan diuji dengan unit test dan build release.
- [x] Tidak ada data sensitif di prompt, laporan, atau screenshot.

## 7. Konteks yang tidak dikirim ke AI

- API key Gemini nyata atau key uji.
- Email, NIK, nomor telepon, nama pengguna.
- Judul/isi catatan pengguna.
- URL privat, header otorisasi, payload request/response.
- Screenshot yang belum disamarkan.

## 8. Batasan

- AI tidak dapat menjalankan emulator atau membaca hasil `run-as`; verifikasi perangkat dilakukan manual.
- AI tidak mengetahui kebijakan institusi atau kewajiban hukum spesifik; kepatuhan UU PDP tetap ditinjau manusia.
- Saran AI dapat kedaluwarsa bila versi paket berubah; verifikasi ulang diperlukan.
