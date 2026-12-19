#!/usr/bin/env bash
set -euo pipefail

app="$PREFIX/libexec/msdial"
mkdir -p "$app" "$PREFIX/bin"

# Omit the Reifycs reader, Windows InChI library and optional LTTng provider.
for file in console/*; do
    case "${file##*/}" in
        lib|x64|libcoreclrtraceptprovider.so) continue ;;
        README.md|LGPL.txt|THIRD-PARTY-LICENSE-README.md) cp "$file" licenses/ ;;
        *) cp -R "$file" "$app/" ;;
    esac
done
cp "$RECIPE_DIR/ATTRIBUTION.txt" licenses/
cp -R licenses "$app/"
chmod 755 "$app"/{MSDIALCUI,createdump}
install -m 755 "$RECIPE_DIR/MSDIALCUI.sh" "$PREFIX/bin/MSDIALCUI"
