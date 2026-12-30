#!/bin/sh
# Builds the program and the plugin into build/. With "install", puts them where the desktop and hosts look.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"
bundle=build/synth-80.vst3/Contents/x86_64-linux
mkdir -p "$bundle"
blood build synthin.app.main -o build/synth-80
blood build vst3 --emit cdylib -o "$bundle/synth-80.so"
[ "${1:-}" = install ] || exit 0
data="${XDG_DATA_HOME:-$HOME/.local/share}"
install -Dm755 build/synth-80 "$HOME/.local/bin/synth-80"
install -Dm755 "$bundle/synth-80.so" "$HOME/.vst3/synth-80.vst3/Contents/x86_64-linux/synth-80.so"
install -Dm644 packaging/synth-80.desktop "$data/applications/synth-80.desktop"
echo "installed: ~/.local/bin/synth-80 and ~/.vst3/synth-80.vst3"
