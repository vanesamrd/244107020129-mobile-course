# Screenshots – Week 15

Semua screenshot diambil dari **emulator Android milik sendiri** (`emulator-5554`, Pixel 9 AVD, Android 17) setelah memasang APK release `1.0.1+3` dari project Week 10. Tidak ada screenshot dashboard atau bukti yang dibuat-buat.

| File | Isi | Catatan |
|---|---|---|
| `01-release-home.png` | Layar utama Notes App pada build release | Menampilkan catatan uji `Catatan beta 1.0.1` (data uji, bukan data pribadi). |
| `02-ai-assistant.png` | Layar AI Assistant sebelum API key diatur | Status "API Key Belum Disetel". |
| `03-api-key-settings.png` | Bottom sheet "Pengaturan Gemini API Key" | Input `obscureText`; keterangan "Disimpan terenkripsi di FlutterSecureStorage". |
| `04-api-key-saved.png` | Setelah menekan "Simpan" | Status berubah menjadi "Gemini AI Siap"; snackbar konfirmasi penyimpanan. |

## Tentang key pada demo

Key yang dimasukkan pada demo adalah **key sintetis** yang tidak valid dan bukan kredensial nyata. Key tersebut tidak ditampilkan pada screenshot (input disamarkan) dan **tidak ditulis** di dokumen mana pun. Setelah demo, data aplikasi dihapus:

```bash
adb shell pm clear com.codelab.notes_app
```

## Bukti non-screenshot

Bukti yang bersifat teks (log, manifest, isi secure storage, hasil `run-as`) disimpan di `../docs/evidence/` agar dapat diverifikasi ulang tanpa mengandalkan gambar.
