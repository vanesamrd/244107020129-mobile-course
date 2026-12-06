# Refleksi – Week 15

Nama : Vanesa Mardiana Putri
NIM : 244107020129
Kelas : TI-3G

Refleksi ini menjawab empat pertanyaan pada modul, berdasarkan temuan dan bukti nyata di `docs/security-review.md`, `docs/threat-model.md`, dan `docs/risk-register.md`.

---

## 1. Risiko keamanan apa yang paling berdampak pada aplikasi Anda dan mengapa?

Risiko yang paling berdampak adalah **kebocoran API key Gemini** (SEC-001) dan **komunikasi yang tidak terjamin** (SEC-002/SEC-007).

Alasannya:

- API key adalah kredensial bernilai langsung. Siapa pun yang memilikinya dapat memakai kuota, menimbulkan biaya, dan mengakses model atas nama pemilik key. Dampaknya tidak hanya teknis, tetapi juga finansial dan reputasi.
- Sebelum diperbaiki, key dikirim pada **query string URL**. URL mudah tercatat di log HTTP, proxy, riwayat jaringan, atau laporan error. Ini contoh nyata bahwa "sudah HTTPS" belum tentu aman: rahasia tetap bisa bocor lewat metadata.
- Komunikasi adalah jalur yang selalu terbuka. Tanpa `usesCleartextTraffic=false` dan network security config, satu endpoint yang salah konfigurasi dapat menurunkan seluruh percakapan ke HTTP. Karena aplikasi mengirim pertanyaan pengguna ke pihak ketiga, dampaknya menyentuh privasi, bukan hanya kredensial.

Prioritas berikutnya adalah **integritas rilis** (debug signing, R-05). Aplikasi yang ditandatangani debug key tidak layak dipercaya untuk distribusi, dan ini risiko yang tidak bisa ditutup hanya dengan perubahan kode.

---

## 2. Kontrol mana yang gagal atau belum ada, dan bagaimana Anda memprioritaskan perbaikannya?

Kontrol yang **gagal/lemah** sebelum Week 15:

- Key di URL query string (SEC-001).
- Manifest release tanpa `allowBackup`, `usesCleartextTraffic`, dan `networkSecurityConfig` (SEC-002).
- "Tes Koneksi" menyimpan key sebelum valid (SEC-003).
- Tidak ada redaksi log/error/crash (SEC-004).
- Opsi secure storage Android tidak eksplisit (SEC-005).

Kontrol yang **belum ada** dan sengaja ditunda:

- Certificate pinning (R-04).
- Enkripsi database catatan/SQLCipher (R-01).
- Signing produksi (R-05).
- Backend perantara agar API key tidak berada di klien (R-03).

Cara memprioritaskan:

1. **Dampak × kemungkinan.** Saya dahulukan temuan yang berdampak tinggi dan mudah terjadi: key di URL, cleartext/backup, dan key tersimpan tanpa validasi.
2. **Biaya perbaikan vs manfaat.** Perbaikan header, manifest, redaksi, dan `testApiKey` bersifat lokal, murah, dan dapat diuji. Karena itu dikerjakan lebih dulu.
3. **Risiko yang perbaikannya bisa menimbulkan masalah baru.** Pinning dan SQLCipher tidak langsung dipasang karena membutuhkan rencana rotasi dan manajemen kunci. Memaksakan keduanya sekarang berpotensi membuat aplikasi tidak bisa diakses atau kehilangan data.
4. **Bukti sebelum klaim.** Setiap perbaikan harus punya test atau bukti perangkat. Temuan yang tidak bisa diverifikasi tidak dimasukkan sebagai "selesai".

---

## 3. Bagian mana dari hasil AI yang Anda tolak setelah verifikasi, dan apa alasannya?

Yang **ditolak atau dikoreksi**:

- **"Aktifkan certificate pinning sekarang."** Ditolak sebagai tindakan langsung. Pinning tanpa backup pin dan prosedur rotasi dapat memutus seluruh pengguna saat sertifikat berganti. Saya pilih network security config (tolak cleartext, hanya CA sistem) lebih dulu, lalu menunda pinning ke R-04.
- **"Enkripsi seluruh database dengan SQLCipher."** Ditunda. Untuk catatan lokal yang tidak disinkronkan, biaya key management dan migrasi belum sepadan. Risiko dicatat sebagai R-01 dengan syarat peninjauan ulang.
- **"Semua API key di repo harus dirotasi segera."** Dikoreksi. Firebase API key di `google-services.json` Week 6 bukan rahasia server; yang tepat adalah membatasi key (API restrictions/App Check). Rotasi darurat tanpa bukti penyalahgunaan justru dapat mengganggu modul lain. Dicatat sebagai R-07.
- **"Obfuscation membuat aplikasi aman."** Ditolak. Obfuscation hanya menyulitkan pembacaan simbol dan bukan enkripsi. Karena itu tidak ada rahasia yang ditanamkan di binary; API key tetap di secure storage. Dicatat sebagai R-09.

Alasan umum penolakan: saran AI benar secara teori, tetapi **tidak lengkap secara operasional**. Keamanan bukan hanya "pasang kontrol X", melainkan mempertimbangkan rotasi, kegagalan, dan dampak ke pengguna.

---

## 4. Risiko sisa apa yang Anda terima, dan dengan justifikasi apa?

| Risiko | Justifikasi penerimaan | Syarat peninjauan ulang |
|---|---|---|
| **R-01** Catatan plaintext di SQLite | Data berada di sandbox aplikasi, `allowBackup=false`, tidak disinkronkan ke server, dan tidak dikirim ke telemetry. Enkripsi database menambah kompleksitas key management yang belum sepadan. | Bila catatan mulai disinkronkan/dibagikan |
| **R-02** Key dapat dicuri dari perangkat root saat runtime | Secure storage melindungi saat tersimpan; memori tidak dapat sepenuhnya dilindungi dari root. | Bila ancaman perangkat root menjadi prioritas |
| **R-03** API key pengguna disimpan di klien | Arsitektur saat ini memakai key pengguna langsung ke Gemini; ini sementara. | Sebelum rilis publik (perlu backend perantara) |
| **R-04** Tanpa certificate pinning | Pinning tanpa rotasi berisiko outage lebih besar daripada manfaatnya saat ini. Network security config sudah menjadi lapisan dasar. | Sprint berikutnya setelah rencana pin siap |
| **R-06** Clipboard/screenshot tidak dibatasi | Copy hanya atas aksi eksplisit pengguna dan bukan kredensial. | Bila data chat dianggap sensitif |
| **R-09** Obfuscation bukan enkripsi | Tidak ada rahasia di binary; obfuscation hanya menaikkan biaya analisis. | — |
| **R-10** Uji hanya emulator | Tidak tersedia perangkat fisik/root yang sah. Keterbatasan dicatat, bukan disamarkan. | Saat perangkat fisik tersedia |

Risiko yang **tidak** saya terima untuk rilis publik: **R-05 debug signing**, **R-03 key di klien untuk skala produksi**, dan **R-07 Firebase key tanpa pembatasan**. Ketiganya harus ditutup sebelum distribusi publik.

---

## 5. Pelajaran utama

1. Keamanan paling sering gagal di **detail kecil**: satu query string, satu atribut manifest, satu baris log.
2. Kontrol harus **bisa diuji**. Perbaikan yang tidak punya test atau bukti perangkat mudah "hilang" saat refactor berikutnya.
3. **Menunda bukan berarti mengabaikan.** Pinning dan SQLCipher ditunda dengan alasan operasional dan dicatat sebagai risiko, bukan disembunyikan.
4. AI berguna untuk mempercepat hipotesis, tetapi **keputusan akhir tetap milik manusia** yang membaca kode, menjalankan test, dan menanggung konsekuensinya.
