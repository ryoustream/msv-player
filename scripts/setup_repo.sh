#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# MSV Player — Setup Repo & Secrets Otomatis
# ============================================================
# PENTING: Skrip ini TIDAK berisi PAT hardcoded di mana pun.
# Autentikasi:
#   gh auth login                (interaktif, disarankan)
# atau
#   export GH_TOKEN="<PAT_kamu>" (di sesi shell LOKAL kamu sendiri)
# ============================================================

REPO_NAME="msv-player"
REPO_VISIBILITY="private"

command -v gh >/dev/null 2>&1 || {
  echo "GitHub CLI (gh) belum terpasang. Install dari: https://cli.github.com/"
  exit 1
}

if ! gh auth status >/dev/null 2>&1; then
  echo "Belum login ke gh CLI. Jalankan salah satu:"
  echo "  gh auth login"
  echo "  export GH_TOKEN=\"<PAT_kamu>\""
  exit 1
fi

OWNER="$(gh api user --jq .login)"
FULL_REPO="${OWNER}/${REPO_NAME}"

echo ">> Membuat repository '${FULL_REPO}' (${REPO_VISIBILITY})..."
if gh repo view "${FULL_REPO}" >/dev/null 2>&1; then
  echo "   Repo sudah ada, lanjut ke tahap secrets."
else
  gh repo create "${REPO_NAME}" --"${REPO_VISIBILITY}" --confirm
fi

echo ">> Inject repository secrets (dienkripsi otomatis via libsodium oleh gh CLI)..."

read -rp  "Path file base64 keystore: " KEYSTORE_B64_PATH
[ -f "$KEYSTORE_B64_PATH" ] || { echo "File tidak ditemukan: $KEYSTORE_B64_PATH"; exit 1; }

read -rsp "KEYSTORE_PASSWORD: " KEYSTORE_PASSWORD; echo
read -rp  "KEY_ALIAS: " KEY_ALIAS
read -rsp "KEY_PASSWORD: " KEY_PASSWORD; echo

gh secret set KEYSTORE_BASE64   --repo "$FULL_REPO" < "$KEYSTORE_B64_PATH"
gh secret set KEYSTORE_PASSWORD --repo "$FULL_REPO" --body "$KEYSTORE_PASSWORD"
gh secret set KEY_ALIAS         --repo "$FULL_REPO" --body "$KEY_ALIAS"
gh secret set KEY_PASSWORD      --repo "$FULL_REPO" --body "$KEY_PASSWORD"

echo ">> Verifikasi secrets yang terpasang:"
gh secret list --repo "$FULL_REPO"

unset KEYSTORE_PASSWORD KEY_ALIAS KEY_PASSWORD
echo ">> Selesai."
