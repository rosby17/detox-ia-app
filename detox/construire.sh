#!/usr/bin/env bash
# Construit « Détox IA.app » : application officielle T3 Code (version dans detox/BASE) + interface de ce dépôt + marque Détox.
# Usage : detox/construire.sh <zip officiel> <dossier de sortie>   (l'interface doit être compilée : apps/web/dist)
set -euo pipefail
zip="${1:?zip officiel}"; sortie="${2:?dossier de sortie}"
ici="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; depot="$(cd "$ici/.." && pwd)"
version="$(tr -d 'v[:space:]' < "$ici/BASE")"
[[ -f "$depot/apps/web/dist/index.html" ]] || { echo "interface non compilée" >&2; exit 1; }
travail="$(mktemp -d "${TMPDIR:-/tmp}/detox-app.XXXXXX")"; trap 'rm -rf "$travail"' EXIT
ditto -x -k "$zip" "$travail/zip"
src="$(find "$travail/zip" -maxdepth 1 -name '*.app' | head -1)"; [[ -n "$src" ]] || { echo "pas d'application dans le zip" >&2; exit 1; }
codesign --verify --deep "$src" || { echo "signature officielle invalide" >&2; exit 1; }
app="$travail/Détox IA.app"; mv "$src" "$app"; res="$app/Contents/Resources"
npx -y @electron/asar extract "$res/app.asar" "$res/app"
rm -rf "$res/app.asar" "$res/app.asar.unpacked" "$res/app-update.yml"
rm -rf "$res/app/apps/server/dist/client"; cp -R "$depot/apps/web/dist" "$res/app/apps/server/dist/client"
node "$ici/marque.mjs" "$res/app/apps/desktop/dist-electron" "$res/app/apps/server/dist/client"
cp "$depot/LICENSE" "$res/LICENCE-T3-CODE.txt"; cp "$ici/MENTIONS.md" "$res/MENTIONS.md"
plist="$app/Contents/Info.plist"; pb() { /usr/libexec/PlistBuddy -c "$1" "$plist"; }
cp "$ici/icones/detox.icns" "$res/detox.icns"
pb "Set :CFBundleIconFile detox.icns"; pb "Delete :CFBundleIconName" 2>/dev/null || true
pb "Set :CFBundleIdentifier com.tools-cl.detoxai"; pb "Set :CFBundleName Detox IA"
pb "Set :CFBundleDisplayName Détox IA" 2>/dev/null || pb "Add :CFBundleDisplayName string Détox IA"
pb "Set :NSHumanReadableCopyright Détox IA. Version non officielle basée sur le code source de T3 Code (licence MIT, T3 Tools Inc.)." 2>/dev/null || true
pb "Delete :ElectronAsarIntegrity" 2>/dev/null || true
pb "Set :CFBundleURLTypes:0:CFBundleURLName Détox IA" 2>/dev/null || true
# Electron cherche ses programmes internes sous le nom de l'application : on les renomme ensemble.
ancien="$(pb 'Print CFBundleExecutable')"
renommer() { # <paquet .app> <ancien nom> <nouveau nom>
  mv "$1/Contents/MacOS/$2" "$1/Contents/MacOS/$3"
  /usr/libexec/PlistBuddy -c "Set :CFBundleExecutable $3" "$1/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c "Set :CFBundleName $3" "$1/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName Détox IA" "$1/Contents/Info.plist" 2>/dev/null || true
}
# Sans accent ici : codesign refuse un exécutable accentué. Le nom affiché vient des fichiers InfoPlist.strings.
renommer "$app" "$ancien" "Detox IA"
for l in fr en; do
  mkdir -p "$res/$l.lproj"
  printf 'CFBundleName = "Détox IA";\nCFBundleDisplayName = "Détox IA";\n' > "$res/$l.lproj/InfoPlist.strings"
done
pb "Add :LSHasLocalizedDisplayName bool true" 2>/dev/null || true
for h in "$app/Contents/Frameworks/$ancien Helper"*.app; do
  nom="$(basename "$h" .app)"; neuf="Detox IA${nom#"$ancien"}"
  renommer "$h" "$nom" "$neuf"; mv "$h" "$app/Contents/Frameworks/$neuf.app"
done
# Signature locale, du plus profond vers l'extérieur (« codesign --deep » plante sur ce paquet).
xattr -cr "$app"
droits="$travail/droits.plist"
cat > "$droits" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>com.apple.security.cs.allow-jit</key><true/>
<key>com.apple.security.cs.allow-unsigned-executable-memory</key><true/>
<key>com.apple.security.cs.disable-library-validation</key><true/>
<key>com.apple.security.automation.apple-events</key><true/>
</dict></plist>
XML
signer() { codesign --force --sign - "$@" 2>&1 | grep -v "replacing existing signature" || true; }
while IFS= read -r -d '' f; do
  file -b "$f" | grep -q "Mach-O" && signer "$f"
done < <(find "$app/Contents/Resources" "$app/Contents/Frameworks" -type f \( -perm -u+x -o -name '*.node' -o -name '*.dylib' \) -print0)
for h in "$app/Contents/Frameworks/"*.app; do signer --entitlements "$droits" "$h"; done
for f in "$app/Contents/Frameworks/"*.framework; do signer "$f"; done
signer --entitlements "$droits" "$app"
codesign --verify --deep --strict "$app"
[[ "$(pb 'Print CFBundleShortVersionString')" == "$version" ]] || { echo "version inattendue" >&2; exit 1; }
mkdir -p "$sortie"; ditto "$app" "$sortie/Détox IA.app"; echo "construit : $sortie/Détox IA.app"
