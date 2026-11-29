# Log Penggunaan AI – Week 14

Nama : Vanesa Mardiana Putri
NIM : 244107020129
Kelas : TI-3G

## 1. Tujuan penggunaan AI

AI digunakan sebagai alat bantu analisis dan penulisan, bukan sebagai sumber kebenaran. Semua saran diverifikasi melalui kode, test, build, dan perangkat uji.

## 2. Ringkasan interaksi

| Waktu | Konteks yang diberikan | Saran AI | Verifikasi |
|---|---|---|---|
| 29 Nov 2026 | Struktur folder Week 10–14, `pubspec.yaml`, `main.dart`, `notes_provider.dart`, CI Week 13 | Menambahkan lapisan telemetry opsional agar aplikasi tetap berjalan tanpa Firebase | `flutter analyze` bersih, 51 test lulus, build AAB/APK berhasil |
| 29 Nov 2026 | Log integration test gagal: `RenderFlex overflowed by 19 pixels`, `empty_state_widget.dart:55` | Mengganti `Padding` + `Column` dengan `SingleChildScrollView` + `mainAxisSize.min` | Integration test `1.0.1+3` lulus; screenshot release tanpa overflow |
| 29 Nov 2026 | Log perangkat: `Failed to load FirebaseOptions from resource` | Menangkap error inisialisasi Firebase dan memakai `NoopTelemetry` | Aplikasi release tetap terbuka; logcat tidak menunjukkan `FATAL EXCEPTION` |
| 29 Nov 2026 | Daftar artefak, versi, hash, dan batasan akses | Menyusun laporan rilis dan memisahkan bukti nyata dari yang belum dilakukan | Hash diverifikasi dengan `shasum -a 256`; screenshot diperiksa manual |

## 3. Contoh konteks log yang disamarkan

Yang dikirim ke AI hanya potongan error teknis:

```text
A RenderFlex overflowed by 19 pixels on the bottom.
Column: .../lib/features/notes/presentation/widgets/empty_state_widget.dart:55:20
constraints: BoxConstraints(0.0<=w<=331.4, 0.0<=h<=213.0)
```

Yang **tidak** dikirim:

- API key Gemini atau token apa pun.
- Email, NIK, nomor telepon, nama tester, atau ID pengguna.
- Judul/isi catatan pengguna.
- URL privat dan payload request/response AI.
- Screenshot yang belum disamarkan.

Nama package `com.codelab.notes_app` dan path project tetap ada karena diperlukan untuk analisis, tetapi bukan data pribadi.

## 4. Cara memverifikasi saran AI

1. **Cocokkan dengan kode**: buka file dan baris yang disebut di stack trace.
2. **Perbaikan minimal**: terapkan perubahan sekecil mungkin, tanpa mengubah alur yang tidak terkait.
3. **Format dan analisis**: `dart format lib test integration_test` dan `flutter analyze --fatal-infos`.
4. **Unit/widget test**: `flutter test` (51 lulus).
5. **Integration test**: `flutter test integration_test/app_test.dart -d emulator-5554` (1 lulus).
6. **Build release**: `flutter build appbundle --release` dan `flutter build apk --release`.
7. **Uji perangkat**: instal APK release, buat catatan, ambil screenshot, periksa logcat.
8. **Tolak klaim tanpa bukti**: saran AI yang tidak dapat dibuktikan tidak dimasukkan sebagai hasil.

## 5. Batasan

- AI tidak memiliki akses ke Firebase/Play Console, sehingga tidak dapat memverifikasi dashboard.
- AI tidak dapat menjamin perilaku di semua perangkat; pengujian tetap dilakukan di emulator.
- AI tidak menggantikan peninjauan keamanan signing, secret, dan konfigurasi rilis.
- Tidak ada data sensitif yang dimasukkan ke prompt.
