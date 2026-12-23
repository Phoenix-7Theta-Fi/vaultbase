#!/usr/bin/env bash
set -euo pipefail

APP="vaultbase"
REPO="Phoenix-7Theta-Fi/vaultbase"
ASSET="vaultbase-linux-x86_64.tar.gz"
SUMFILE="${ASSET}.sha256"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="$HOME/.local/share/vaultbase"
BIN_DIR="$HOME/.local/bin"
APPS_DIR="$HOME/.local/share/applications"
NO_DEPS=0

for arg in "$@"; do
  case "$arg" in
    --no-deps) NO_DEPS=1 ;;
    -h|--help)
      cat <<HELP
Install VaultBase for the current Linux user.

Usage: ./install.sh [--no-deps]

Omarchy/Arch dependencies are installed with pacman when needed. The app itself
installs only under ~/.local and never requires a system-wide installation.
HELP
      exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "VaultBase currently supports Linux only." >&2
  exit 1
fi
if [[ "$(uname -m)" != "x86_64" ]]; then
  echo "This prebuilt VaultBase archive is for x86_64 Linux only." >&2
  exit 1
fi

install_deps() {
  [[ "$NO_DEPS" == 1 ]] && return 0
  if ! command -v pacman >/dev/null 2>&1; then
    echo "pacman not found; skipping automatic dependency installation."
    echo "Needed libraries: Wayland/XCB, xkbcommon, Vulkan loader, FreeType, HarfBuzz, Fontconfig, and PulseAudio-compatible parec/paplay."
    return 0
  fi

  local packages=(wayland libxkbcommon libxcb vulkan-icd-loader freetype2 harfbuzz fontconfig)
  if ! command -v parec >/dev/null 2>&1 || ! command -v paplay >/dev/null 2>&1; then
    packages+=(pipewire-pulse)
  fi

  local missing=()
  local pkg
  for pkg in "${packages[@]}"; do
    pacman -Q "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
  done

  if ((${#missing[@]})); then
    echo "Installing missing Omarchy/Arch packages: ${missing[*]}"
    sudo pacman -S --needed --noconfirm "${missing[@]}"
  fi
}

fetch_archive() {
  local out_dir="$1"
  if [[ -f "$SCRIPT_DIR/dist/$ASSET" ]]; then
    cp "$SCRIPT_DIR/dist/$ASSET" "$out_dir/$ASSET"
    if [[ -f "$SCRIPT_DIR/dist/$SUMFILE" ]]; then
      cp "$SCRIPT_DIR/dist/$SUMFILE" "$out_dir/$SUMFILE"
    fi
    return 0
  fi

  if ! command -v curl >/dev/null 2>&1; then
    if command -v pacman >/dev/null 2>&1 && [[ "$NO_DEPS" == 0 ]]; then
      sudo pacman -S --needed --noconfirm curl
    else
      echo "curl is required to download the VaultBase release archive." >&2
      exit 1
    fi
  fi

  echo "Downloading VaultBase release archive..."
  curl -fL "https://github.com/$REPO/releases/latest/download/$ASSET" -o "$out_dir/$ASSET"
  curl -fL "https://github.com/$REPO/releases/latest/download/$SUMFILE" -o "$out_dir/$SUMFILE"
}

verify_archive() {
  local dir="$1"
  [[ -f "$dir/$SUMFILE" ]] || return 0
  local expected actual
  expected="$(awk 'NR==1 {print $1}' "$dir/$SUMFILE")"
  actual="$(sha256sum "$dir/$ASSET" | awk '{print $1}')"
  if [[ "$expected" != "$actual" ]]; then
    echo "SHA256 mismatch for $ASSET" >&2
    echo "expected: $expected" >&2
    echo "actual:   $actual" >&2
    exit 1
  fi
}

install_deps

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
fetch_archive "$work"
verify_archive "$work"

mkdir -p "$work/extract"
tar -xzf "$work/$ASSET" -C "$work/extract"

rm -rf "$PREFIX"
mkdir -p "$(dirname "$PREFIX")" "$BIN_DIR" "$APPS_DIR"
mv "$work/extract" "$PREFIX"
chmod +x "$PREFIX/bin/vaultbase"

cat > "$BIN_DIR/vaultbase" <<LAUNCHER
#!/usr/bin/env bash
exec "$PREFIX/bin/vaultbase" "\$@"
LAUNCHER
chmod +x "$BIN_DIR/vaultbase"

cat > "$APPS_DIR/vaultbase.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=VaultBase
Comment=Dark native notes, tables, graph, and AI voice workspace
Exec=$BIN_DIR/vaultbase
Icon=applications-office
Terminal=false
Categories=Office;Utility;
Keywords=notes;tables;database;graph;voice;ai;
StartupNotify=true
DESKTOP

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$APPS_DIR" >/dev/null 2>&1 || true
fi

echo "VaultBase installed."
echo "Launch it from your app launcher or run: vaultbase"
echo "Open the Assistant panel and enter your Gemini API key and Nous API key, then choose Save keys."
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "Note: $BIN_DIR is not currently in PATH; restart your shell or use the app launcher." ;;
esac
