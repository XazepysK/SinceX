#!/bin/sh
# SinceX installer (Linux/Termux/Android)
# curl -fsSL https://raw.githubusercontent.com/XazepysK/SinceX/main/install.sh | sh
set -eu

YES=0
for a in "$@"; do
  case "$a" in --yes|-y) YES=1 ;; esac
done
[ "${SINCEX_YES:-0}" = "1" ] && YES=1

OWNER="XazepysK"
REPO="SinceX"
TAG="bin"

uname_s=$(uname -s 2>/dev/null || echo unknown)
uname_m=$(uname -m 2>/dev/null || echo unknown)

case "$uname_m" in
  x86_64|amd64) ARCH="x86_64" ;;
  aarch64) ARCH="aarch64" ;;
  arm64) ARCH="arm64" ;;
  armv7*|armv8l|armhf|arm) ARCH="arm" ;;
  i686|i386|x86) ARCH="x86" ;;
  *) echo "Unsupported arch: $uname_m"; exit 1 ;;
esac

OS="linux"
if [ -n "${PREFIX:-}" ] && echo "${PREFIX}" | grep -q "com.termux"; then
  OS="termux"
elif [ "$(uname -o 2>/dev/null || true)" = "Android" ]; then
  OS="android"
fi

case "$uname_s" in
  Linux) ;;
  Darwin) echo "macOS binary not available."; exit 1 ;;
  MINGW*|MSYS*|CYGWIN*) echo "Use Windows installer: irm https://raw.githubusercontent.com/XazepysK/SinceX/main/install.ps1 | iex"; exit 1 ;;
  *) echo "Unsupported OS: $uname_s"; exit 1 ;;
esac

ASSET="sincex-${OS}-${ARCH}"
URL="https://github.com/${OWNER}/${REPO}/releases/download/${TAG}/${ASSET}"

if [ "$OS" = "termux" ]; then
  DEST_DIR="${PREFIX:-/data/data/com.termux/files/usr}/bin"
else
  DEST_DIR="${HOME}/.local/bin"
fi
DEST="$DEST_DIR/sx"

echo "Detected: $OS/$ARCH"
echo "Asset: $ASSET"
echo "Install target: $DEST_DIR"

if [ "$YES" -ne 1 ]; then
  printf 'Install SinceX (%s/%s) to %s? [y/N]: ' "$OS" "$ARCH" "$DEST_DIR"
  read ans || ans=""
  case "$ans" in y|Y|yes|YES) ;; *) echo "Cancelled."; exit 1;; esac
fi

TMP=$(mktemp -d 2>/dev/null || mktemp -d -t sincex)
cleanup(){ rm -rf "$TMP"; }
trap cleanup EXIT INT TERM

echo "Downloading $URL"
if command -v curl >/dev/null 2>&1; then
  curl -fL --retry 3 -o "$TMP/sx" "$URL"
elif command -v wget >/dev/null 2>&1; then
  wget -O "$TMP/sx" "$URL"
else
  echo "Need curl or wget"; exit 1
fi

[ -s "$TMP/sx" ] || { echo "Download failed"; exit 1; }
mkdir -p "$DEST_DIR"
cp -f "$TMP/sx" "$DEST"
chmod 755 "$DEST"

if [ "$OS" != "termux" ]; then
  LINE='export PATH="$HOME/.local/bin:$PATH"'
  for rc in "$HOME/.profile" "$HOME/.bashrc"; do
    if [ -f "$rc" ]; then
      grep -F "$HOME/.local/bin" "$rc" >/dev/null 2>&1 || printf '\n%s\n' "$LINE" >> "$rc"
    else
      printf '%s\n' "$LINE" > "$rc"
    fi
  done
  if [ -f "$HOME/.zshrc" ]; then
    grep -F "$HOME/.local/bin" "$HOME/.zshrc" >/dev/null 2>&1 || printf '\n%s\n' "$LINE" >> "$HOME/.zshrc"
  fi
fi

echo "Installed: $DEST"
if [ "$YES" -ne 1 ]; then
  printf 'Install/check dependencies now (runs: sx setup)? [y/N]: '
  read dep || dep=""
  case "$dep" in y|Y|yes|YES) "$DEST" setup || true ;; *) echo "Skipped dependency setup. Run: sx setup";; esac
else
  "$DEST" setup --yes || true
fi

echo "Done. Reopen shell/terminal, then run: sx --help"
