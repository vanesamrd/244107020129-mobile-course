# Risk Register – Notes App (Week 10)

Nama : Vanesa Mardiana Putri
NIM : 244107020129
Kelas : TI-3G

Register ini mencatat **risiko sisa** setelah hardening Week 15, bukan daftar keinginan. Setiap risiko yang diterima memiliki justifikasi eksplisit dan syarat peninjauan ulang.

Skala severity: Rendah / Sedang / Tinggi.
Keputusan: **Mitigasi** (dikerjakan), **Terima** (disetujui dengan alasan), **Tunda** (dikerjakan pada kondisi tertentu).

| ID | Risiko | Aset | L | I | Severity | Keputusan | Justifikasi | Pemilik | Tinjau ulang |
|---|---|---|---|---|---|---|---|---|---|
| R-01 | Catatan tersimpan plaintext di SQLite app-private | Isi catatan | Sedang | Sedang | Sedang | **Terima** | Data berada di sandbox aplikasi, `allowBackup=false`, tidak disinkronkan ke server, dan tidak dikirim ke telemetry. Enkripsi database (SQLCipher) menambah kompleksitas/key management yang belum sepadan untuk catatan lokal. | Tim aplikasi | Sebelum fitur sinkronisasi/berbagi catatan |
| R-02 | API key tetap bisa dicuri dari perangkat yang di-root saat aplikasi berjalan | API key | Rendah | Tinggi | Sedang | **Terima** | Secure storage melindungi saat tersimpan; data di memori tidak dapat sepenuhnya dilindungi dari root. Mitigasi lanjutan: key berumur pendek/backend perantara. | Tim aplikasi | Saat backend perantara tersedia |
| R-03 | API key Gemini milik pengguna disimpan di perangkat (bukan backend) | API key | Sedang | Tinggi | Tinggi | **Terima sementara** | Arsitektur saat ini memakai key pengguna langsung ke Gemini. Untuk produksi, key sebaiknya tidak berada di klien; gunakan backend perantara + token berumur pendek. | Tim aplikasi | Sebelum rilis publik |
| R-04 | Certificate pinning belum diterapkan | Lalu lintas API | Rendah | Tinggi | Sedang | **Tunda** | Pinning tanpa backup pin dan rotasi dapat memutus seluruh pengguna saat sertifikat berganti. Network security config (tolak cleartext, hanya CA sistem) sudah aktif sebagai lapisan dasar. Syarat: siapkan pin utama + backup, masa berlaku, prosedur rotasi, dan uji jalur gagal. | Tim aplikasi | Sprint berikutnya |
| R-05 | Release masih ditandatangani debug key | Integritas APK | Sedang | Tinggi | Tinggi | **Mitigasi (terbuka)** | Keystore produksi belum dibuat pada lingkungan ini. Template `key.properties.example` dan dukungan secrets CI sudah tersedia. Rilis publik **ditahan** sampai signing benar. | Tim rilis | Sebelum unggah ke Play Store |
| R-06 | Clipboard/screenshot layar chat tidak dibatasi | Riwayat chat | Sedang | Rendah | Rendah | **Terima** | Copy hanya terjadi atas aksi eksplisit pengguna dan tidak memuat kredensial. `FLAG_SECURE` global akan menghalangi dokumentasi dan tidak sebanding untuk data catatan biasa. | Tim aplikasi | Bila data chat dianggap sensitif |
| R-07 | `google-services.json` Week 6 ter-track dan memuat Firebase API key | Konfigurasi proyek | Rendah | Sedang | Rendah–Sedang | **Mitigasi (observasi)** | Firebase API key bukan rahasia server, tetapi harus dibatasi (API restrictions/App Check). File berada di luar scope aplikasi Week 10 dan tidak diubah agar tidak mengganggu modul lain. | Pemilik repo | Sebelum rilis modul Week 6 |
| R-08 | Dependensi usang | Rantai pasok | Sedang | Sedang | Sedang | **Mitigasi berkelanjutan** | `pubspec.lock` mengunci versi; `flutter pub outdated` menunjukkan 53 paket punya versi lebih baru yang tidak kompatibel dengan constraint. Pembaruan harus diuji, bukan dilakukan buta. | Tim aplikasi | Setiap sprint |
| R-09 | Obfuscation bukan enkripsi; string masih dapat diekstrak | Integritas APK | Sedang | Rendah | Rendah | **Terima** | Obfuscation + split debug info menyulitkan analisis, tetapi bukan kontrol kerahasiaan. Tidak ada rahasia yang ditanamkan di binary. | Tim aplikasi | — |
| R-10 | Uji dinamis hanya pada emulator | Validasi | Sedang | Rendah | Rendah | **Terima** | Tidak tersedia perangkat fisik/root yang sah untuk pengujian lebih luas. Emulator menampilkan perilaku storage dan manifest; keterbatasan dicatat. | Tim QA | Saat perangkat fisik tersedia |

---

## 1. Risiko yang secara sadar diterima (ringkas)

1. **R-01 – SQLite plaintext.** Diterima karena sandbox + `allowBackup=false` + tidak ada sinkronisasi. Akan ditinjau bila catatan mulai dibagikan/disinkronkan.
2. **R-04 – Tanpa certificate pinning.** Ditunda sampai rencana rotasi pin siap; memaksakan pinning sekarang berisiko lebih besar (outage) daripada manfaatnya.
3. **R-06 – Clipboard/screenshot.** Diterima karena aksi pengguna eksplisit dan bukan kredensial.
4. **R-09 – Obfuscation bukan enkripsi.** Diterima karena tidak ada rahasia di binary.
5. **R-10 – Uji hanya emulator.** Diterima dengan keterbatasan yang didokumentasikan.

## 2. Risiko yang tidak boleh diterima untuk rilis publik

- **R-05 – Debug signing.** Harus ditutup sebelum distribusi publik.
- **R-03 – API key pengguna di klien** (untuk skala produksi). Perlu backend perantara.
- **R-07 – Firebase key tanpa pembatasan** pada modul yang dirilis.

## 3. Kriteria peninjauan ulang

Register ini ditinjau ulang ketika:

- ada fitur baru yang menyentuh autentikasi, penyimpanan, atau jaringan;
- sertifikat/domain API berubah (relevan untuk R-04);
- keystore produksi dan pipeline signing tersedia (R-05);
- data catatan mulai disinkronkan atau dibagikan (R-01);
- terjadi insiden keamanan atau temuan scanner baru.

## 4. Hubungan dengan OWASP Mobile Top 10

| Risiko | OWASP |
|---|---|
| R-01, R-02, R-03 | M1, M9 |
| R-04 | M5 |
| R-05 | M8 |
| R-06 | M6 |
| R-07 | M1, M2 |
| R-08 | M2 |
| R-09 | M7 |
