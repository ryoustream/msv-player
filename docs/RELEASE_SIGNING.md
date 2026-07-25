# Release Signing — MSV Player

## 1. Generate keystore (berlaku 25 tahun / 9125 hari)

```bash
keytool -genkeypair -v \
  -keystore release.jks \
  -alias msvplayer \
  -keyalg RSA -keysize 4096 \
  -validity 9125 \
  -storetype JKS \
  -dname "CN=MSV Player, OU=Engineering, O=ACCR, L=Batam, ST=Riau Islands, C=ID"
```

Simpan store password & key password di password manager — nilai ini menjadi
`KEYSTORE_PASSWORD` dan `KEY_PASSWORD`.

## 2. Konversi ke Base64

**Linux/Mac:**
```bash
base64 -w 0 release.jks > release_base64.txt   # GNU base64
# macOS (BSD base64): base64 -i release.jks -o release_base64.txt
```

**Windows (PowerShell):**
```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("release.jks")) | Out-File -Encoding ascii release_base64.txt
```

## 3. Inject ke GitHub Secrets

Jalankan `scripts/setup_repo.sh` dan ikuti prompt-nya, atau manual:

```bash
gh secret set KEYSTORE_BASE64   --repo <owner>/msv-player < release_base64.txt
gh secret set KEYSTORE_PASSWORD --repo <owner>/msv-player --body "<password>"
gh secret set KEY_ALIAS         --repo <owner>/msv-player --body "msvplayer"
gh secret set KEY_PASSWORD      --repo <owner>/msv-player --body "<password>"
```

**JANGAN PERNAH** commit `release.jks` atau `release_base64.txt` ke repo —
keduanya sudah masuk `.gitignore`.
