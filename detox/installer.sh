#!/usr/bin/env bash
# Installe « Détox IA.app » dans /Applications et prépare ses réglages (~/.detox-ia). Tes réglages existants ne sont jamais écrasés.
# Usage : detox/installer.sh <Détox IA.app construite par construire.sh>
set -euo pipefail
source="${1:?application construite}"; ici="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cible="${DETOX_APPLICATIONS:-/Applications}/Détox IA.app"; donnees="${DETOX_DONNEES:-$HOME/.detox-ia}/userdata"
codesign --verify --deep "$source"
if pgrep -f "$cible/Contents/MacOS" >/dev/null; then echo "Ferme d'abord Détox IA." >&2; exit 1; fi
if [[ -e "$cible" ]]; then
  [[ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$cible/Contents/Info.plist")" == "com.tools-cl.detoxai" ]] || { echo "une autre application porte déjà ce nom" >&2; exit 1; }
  ancienne="${DETOX_DONNEES:-$HOME/.detox-ia}/application-precedente"; mkdir -p "$ancienne"; mv "$cible" "$ancienne/$(date +%Y%m%d-%H%M%S).app"
fi
ditto "$source" "$cible"
mkdir -p "$donnees/themes"
[[ -s "$donnees/environment-id" ]] || uuidgen | tr '[:upper:]' '[:lower:]' | tr -d '\n' > "$donnees/environment-id"
sed "s/__LOCAL_ENVIRONMENT_ID__/$(tr -d '[:space:]' < "$donnees/environment-id")/" "$ici/themes/detox-ia.json" > "$donnees/themes/detox-ia.json"
maintenant="$(date -u +%Y-%m-%dT%H:%M:%S.000Z)"
[[ -e "$donnees/settings.json" ]] || sed "s/__NOW__/$maintenant/g" "$ici/settings/settings.json" > "$donnees/settings.json"
[[ -e "$donnees/client-settings.json" ]] || cp "$ici/settings/client-settings.json" "$donnees/client-settings.json"
echo "installé : $cible"
