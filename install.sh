#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
SCRIPT="$ROOT_DIR/universal-file-converter.sh"

mkdir -p "$BIN_DIR"
chmod u+x "$SCRIPT"

ln -sf "$SCRIPT" "$BIN_DIR/videos-to-mp4"
ln -sf "$SCRIPT" "$BIN_DIR/images-to-png"
ln -sf "$SCRIPT" "$BIN_DIR/audio-to-mp3"
ln -sf "$SCRIPT" "$BIN_DIR/files-to-format"

ensure_path_line='export PATH="$HOME/.local/bin:$PATH"'

add_path_if_needed() {
  local file="$1"
  [ -f "$file" ] || touch "$file"
  if ! grep -Fq "$ensure_path_line" "$file"; then
    {
      printf '\n# Universal File Converter commands\n'
      printf '%s\n' "$ensure_path_line"
    } >> "$file"
  fi
}

case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *)
    [ -n "${BASH_VERSION:-}" ] && add_path_if_needed "$HOME/.bashrc"
    [ -n "${ZSH_VERSION:-}" ] && add_path_if_needed "$HOME/.zshrc"
    ;;
esac

printf 'Installed commands:\n'
printf '  %s/videos-to-mp4\n' "$BIN_DIR"
printf '  %s/images-to-png\n' "$BIN_DIR"
printf '  %s/audio-to-mp3\n' "$BIN_DIR"
printf '  %s/files-to-format\n' "$BIN_DIR"
printf '\nRun: videos-to-mp4 --help\n'
