# MSV Player

Android media player kelas atas dengan RIFE AI frame interpolation, backend grafis
fleksibel (Vulkan/OpenGL ES/SkiaVK/SkiaGL/ANGLE), low-latency audio (AAudio → OpenSL ES
→ AudioTrack), dan subtitle ASS/SSA yang dirender penuh via `libass` di lapisan native.

- **Package:** `com.accr.msvp`
- **Min SDK:** 31 · **Target/Compile SDK:** 35
- **ABI:** `arm64-v8a` saja (64-bit). RIFE selalu unlocked, mencakup perangkat ARMv9+ (kompatibel biner). Dukungan `armeabi-v7a` (32-bit) tidak disertakan.

## Struktur

```
app/src/main/cpp/          Lapisan native (CMake, render backend, JNI bridge)
third_party/                Output build libass + dependensi (lihat scripts/build_libass.sh)
scripts/                    Otomasi repo GitHub & build dependensi native
docs/RELEASE_SIGNING.md     Panduan keystore & GitHub Secrets
.github/workflows/          CI: build & sign APK release (arm64-v8a)
```

## Build lokal

```bash
export ANDROID_NDK_HOME=/path/ke/ndk/26.1.10909125
./scripts/build_libass.sh      # sekali saja, hasil di third_party/
./gradlew assembleDebug        # signing pakai dummy config, aman untuk lokal
```

## Release

Push ke `main`/`master` — GitHub Actions akan build APK (arm64-v8a) dan sign
menggunakan secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`).
Lihat `docs/RELEASE_SIGNING.md` untuk setup awal.

## Status implementasi

- [x] Skeleton modul Android + Gradle KTS (versioning dinamis, target arm64-v8a, signing)
- [x] CMake + JNI bridge + render backend OpenGL ES (test-pattern hidup end-to-end)
- [ ] Backend Vulkan / SkiaVK / SkiaGL / ANGLE (factory sudah ada slotnya)
- [ ] Decoder video (MediaCodec/FFmpeg)
- [ ] Pipeline audio AAudio + fallback OpenSL ES
- [ ] Compositor libass di atas surface render
- [ ] Model RIFE
