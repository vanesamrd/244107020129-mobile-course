# Template Release Signing – Notes App

Dokumen ini menjelaskan template signing yang sudah ditambahkan. Keystore produksi **belum dibuat**; selama `android/key.properties` tidak ada, build release tetap memakai **debug key** sebagai fallback.

## 1. File yang disiapkan

| File | Fungsi |
|---|---|
| `10-week-10-ai-feature-integration/android/key.properties.example` | Contoh konfigurasi, aman di-commit |
| `10-week-10-ai-feature-integration/android/app/build.gradle.kts` | Membaca `key.properties` dan memakai signing release bila tersedia |
| `10-week-10-ai-feature-integration/android/.gitignore` | Mengabaikan `key.properties`, `*.keystore`, dan `*.jks` |
| `.github/workflows/flutter-ci.yml` | Membuat `key.properties` dari GitHub Actions secrets bila tersedia |

## 2. Membuat keystore lokal

Jalankan dari folder `10-week-10-ai-feature-integration/android`:

```bash
keytool -genkey -v \
  -keystore app/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload
```

Simpan password di password manager. Jangan menaruh keystore atau password di repository.

## 3. Mengaktifkan signing lokal

```bash
cd 10-week-10-ai-feature-integration/android
cp key.properties.example key.properties
```

Isi `key.properties`:

```properties
storePassword=<password-keystore>
keyPassword=<password-key>
keyAlias=upload
storeFile=upload-keystore.jks
```

`storeFile` relatif terhadap modul `android/app/`, sehingga keystore berada di:

```text
10-week-10-ai-feature-integration/android/app/upload-keystore.jks
```

Build ulang:

```bash
cd 10-week-10-ai-feature-integration
flutter build appbundle --release
flutter build apk --release
```

Verifikasi sertifikat APK:

```bash
APKSIGNER=$(find "$HOME/Library/Android/sdk/build-tools" -name apksigner | sort | tail -1)
"$APKSIGNER" verify --print-certs build/app/outputs/flutter-apk/app-release.apk
```

Pastikan certificate DN bukan `CN=Android Debug`.

## 4. Signing di GitHub Actions

Tambahkan repository secrets berikut:

| Secret | Isi |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Isi file `.jks` yang di-encode base64 |
| `ANDROID_KEYSTORE_PASSWORD` | Password keystore |
| `ANDROID_KEY_PASSWORD` | Password key |
| `ANDROID_KEY_ALIAS` | Alias key, misalnya `upload` |

Membuat base64 di macOS/Linux:

```bash
base64 -i android/app/upload-keystore.jks | tr -d '\n'
```

Workflow akan:

1. Menjalankan format, analyze, dan test.
2. Jika `ANDROID_KEYSTORE_BASE64` terisi, menulis `android/app/upload-keystore.jks` dan `android/key.properties`.
3. Build APK/AAB release dengan signing produksi.
4. Jika secret tidak tersedia, build tetap berjalan dengan debug fallback dan menampilkan peringatan di log.

Tidak ada password atau isi keystore yang dicetak ke log.

## 5. Status saat ini

- Template dan jalur CI sudah tersedia.
- Keystore produksi belum dibuat dan secret belum diisi.
- Artefak `1.0.1+3` yang diuji masih ditandatangani **debug key**.
- Sebelum rilis publik: buat keystore, isi secrets, build ulang, verifikasi sertifikat, lalu unggah AAB baru.
