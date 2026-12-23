#!/usr/bin/env bash
set -euo pipefail

version="1.11.9"
cache_root="${XDG_CACHE_HOME:-$HOME/.cache}/figma-make-quarto"
install_dir="$cache_root/$version"
quarto_bin="$install_dir/bin/quarto"

if [[ ! -x "$quarto_bin" ]]; then
  archive="$cache_root/quarto-$version-linux-amd64.tar.gz"
  mkdir -p "$cache_root"
  curl -fsSL -o "$archive" \
    "https://github.com/quarto-dev/quarto-cli/releases/download/v$version/quarto-$version-linux-amd64.tar.gz"
  rm -rf "$install_dir"
  mkdir -p "$install_dir"
  tar -xzf "$archive" --strip-components=1 -C "$install_dir"
  rm -f "$archive"
fi

exec "$quarto_bin" "$@"
