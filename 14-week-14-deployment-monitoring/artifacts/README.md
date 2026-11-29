# Beta Release Artifacts – 1.0.1+3

Folder ini menyimpan salinan lokal kandidat rilis. File biner **tidak di-commit** ke Git karena berisi build release dan tidak boleh dibagikan publik.

| File | Ukuran | SHA-256 |
|---|---:|---|
| `app-release-1.0.1+3.aab` | 50 MB | `95f1c872179da9dc80a434333f2400ef0fa21ad2e89acafe77000e7421fe9c9c` |
| `app-release-1.0.1+3.apk` | 50 MB | `77633f3b57734ea2e953b4ed03acf3e0762ff2cb18d32f8b0a0cf6091d3affe6` |

Sumber build:

```text
10-week-10-ai-feature-integration/build/app/outputs/bundle/release/app-release.aab
10-week-10-ai-feature-integration/build/app/outputs/flutter-apk/app-release.apk
```

Verifikasi checksum:

```bash
cd 14-week-14-deployment-monitoring/artifacts
shasum -a 256 -c SHA256SUMS
```

Catatan: AAB/APK ini ditandatangani dengan **debug key** karena keystore produksi belum tersedia. Jangan unggah ke Play Store publik dalam kondisi ini.
