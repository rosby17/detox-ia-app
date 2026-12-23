#!/usr/bin/env bash
# Installe Détox IA sur un Mac à puce Apple, sans Node.js ni compte GitHub :
#   curl -fsSL https://raw.githubusercontent.com/rosby17/detox-ia-app/main/detox/installer-mac.sh | bash
# Télécharge l'application construite avec detox/construire.sh, vérifie son empreinte, puis la met dans /Applications.
# L'application n'est pas signée avec un certificat Apple : l'empreinte ci-dessous garantit que le fichier est bien le nôtre.
# Rien n'est lancé en administrateur. Tes réglages (~/.detox-ia) sont gardés.
set -euo pipefail
VERSION="mac-v1.0.0"
EMPREINTE="cbc29d6e316d06e659d01222ec9dfaa13bbfb5597ba6b8112cbd6faacb37971f"
TAILLE=280174971
ADRESSE="${DETOX_ADRESSE:-https://github.com/rosby17/detox-ia-app/releases/download/$VERSION/Detox-IA-mac-arm64.zip}"

installer() {
  arret() { echo "Installation arrêtée : $*" >&2; exit 1; }
  [[ "$(uname -s)" == Darwin ]] || arret "cette commande est réservée au Mac."
  # hw.optional.arm64 répond juste même dans un Terminal ouvert avec Rosetta.
  [[ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" == 1 ]] || arret "il faut un Mac avec une puce Apple (M1 ou plus récente)."
  local applications="${DETOX_APPLICATIONS:-/Applications}"
  [[ -w "$applications" ]] || arret "tu n'as pas le droit d'écrire dans $applications. Ouvre un compte administrateur du Mac, puis recommence."
  if pgrep -f "$applications/Détox IA.app/Contents/MacOS" >/dev/null; then arret "ferme d'abord Détox IA, puis relance la commande."; fi
  (( $(df -k "$HOME" | awk 'NR==2 {print $4}') > 3000000 )) || arret "il faut 3 Go libres sur le Mac."

  travail="$(mktemp -d "${TMPDIR:-/tmp}/detox-ia.XXXXXX")"
  trap 'rm -rf "$travail"' EXIT
  echo "1/3 Téléchargement de Détox IA $VERSION"
  # Une connexion qui coupe ne fait pas repartir de zéro : le morceau déjà reçu est gardé et complété, même si on relance la commande.
  local cache="$HOME/Library/Caches/detox-ia-installation" fichier avant sans_progres=0
  mkdir -p "$cache"; fichier="$cache/$VERSION.zip"
  recu() { stat -f%z "$fichier" 2>/dev/null || echo 0; }
  while (( $(recu) < TAILLE )); do
    avant=$(recu)
    curl -fL --http1.1 --connect-timeout 20 --speed-limit 1000 --speed-time 30 -C - --progress-bar -o "$fichier" "$ADRESSE" && break
    if (( $(recu) > avant )); then sans_progres=0; else sans_progres=$((sans_progres + 1)); fi
    (( sans_progres < 6 )) || arret "la connexion coupe trop souvent. Relance la même commande plus tard : le téléchargement reprendra à $(( $(recu) * 100 / TAILLE )) %."
    echo "La connexion a coupé à $(( $(recu) * 100 / TAILLE )) %. Reprise dans quelques secondes."
    sleep "${DETOX_PAUSE:-5}"
  done
  echo "2/3 Vérification du fichier"
  [[ "$(shasum -a 256 "$fichier" | cut -d' ' -f1)" == "$EMPREINTE" ]] || { rm -f "$fichier"; arret "le fichier reçu est abîmé ou modifié. Rien n'a été installé, relance la commande."; }
  ditto -x -k "$fichier" "$travail/contenu"
  echo "3/3 Installation"
  bash "$travail/contenu/Detox-IA/detox/installer.sh" "$travail/contenu/Detox-IA/Détox IA.app" >/dev/null || arret "la copie dans $applications a échoué."
  rm -f "$fichier"; rmdir "$cache" 2>/dev/null || true
  echo "Détox IA est installée. Ouvre-la depuis le dossier Applications."
  command -v opencode >/dev/null || [[ -x "$HOME/.opencode/bin/opencode" ]] || echo "Il manque OpenCode, que l'application utilise. Installe-le et mets ta clé avec https://detoxai.tools-cl.com/documentation"
}
# Tout est dans une fonction : si le téléchargement de ce script est coupé, rien ne s'exécute à moitié.
installer
