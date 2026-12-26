#!/usr/bin/env bash
# Builds AnimalShowz.apk with NVGT on NixOS.
# Needs: NVGT (NVGT=/path/to/nvgt) and the signing key in KEYHOME
# (.nvgt_android.keystore). Keep that key safe and never use a new one, or
# updates will not install over the old app.
# NVGT 0.90 passes empty arguments to aapt2, which aapt2 refuses, so the
# SDK is linked into a temporary folder with an aapt2 that drops them.
set -euo pipefail
cd "$(dirname "$0")/.."
export NVGT=${NVGT:-$HOME/Downloads/nvgt/nvgt}
export KEYHOME=${KEYHOME:-$HOME/.local/share/animal-showz-android-key}
[ -f "$KEYHOME/.nvgt_android.keystore" ] || { echo "The signing key is not in $KEYHOME. Stopping, so no new key is made."; exit 1; }
nix-shell tools/android.nix --run '
  set -euo pipefail
  S=$(mktemp -d /tmp/azsdk.XXXX); trap "rm -rf $S" EXIT
  B=build-tools/36.0.0
  for e in "$ANDROID_SDK"/*; do [ "$(basename "$e")" = build-tools ] || ln -s "$e" "$S/"; done
  mkdir -p "$S/$B"
  for e in "$ANDROID_SDK/$B"/*; do ln -s "$e" "$S/$B/"; done
  rm "$S/$B/aapt2"
  printf "#!/usr/bin/env bash\nargs=()\nfor a in \"\$@\"; do [ -n \"\$a\" ] && args+=(\"\$a\"); done\nexec %s \"\${args[@]}\"\n" "$ANDROID_SDK/$B/aapt2" > "$S/$B/aapt2"
  chmod +x "$S/$B/aapt2"
  export LD_LIBRARY_PATH=$(nix-build "<nixpkgs>" -A dbus.lib --no-out-link)/lib:$(nix-build "<nixpkgs>" -A libarchive.lib --no-out-link)/lib
  HOME=$KEYHOME ANDROID_HOME=$S "$NVGT" -c -pandroid -Q animal_showz.nvgt
' | tail -3
ls -la AnimalShowz.apk
