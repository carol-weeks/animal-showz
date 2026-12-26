#!/usr/bin/env bash
# Install Animal Showz for just you on Sona. Run: sona/install-local.sh
# It appears in the menu under Games. To remove it: sona/install-local.sh remove
# Your animals, settings and saved game stay in ~/.local/share/SonaGroop/AnimalShowz.
set -euo pipefail
cd "$(dirname "$0")/.."
SHARE=${XDG_DATA_HOME:-$HOME/.local/share}
LINK=$SHARE/animal-showz/app
if [ "${1:-}" = remove ]; then
  rm -f "$LINK" "$SHARE/applications/animal-showz.desktop"
  echo "Animal Showz removed from the menu."
  exit 0
fi
mkdir -p "$SHARE/animal-showz" "$SHARE/applications"
nix-build default.nix -o "$LINK" >/dev/null
sed "s|^Exec=.*|Exec=$LINK/bin/animal-showz|" sona/animal-showz.desktop > "$SHARE/applications/animal-showz.desktop"
command -v update-desktop-database >/dev/null && update-desktop-database "$SHARE/applications" 2>/dev/null || true
echo "Animal Showz installed. Find it in the menu under Games."
