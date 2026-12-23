#!/usr/bin/env bash
# Installe Détox IA sur un Mac à puce Apple, sans Node.js ni compte GitHub :
#   curl -fsSL https://raw.githubusercontent.com/rosby17/detox-ia-app/main/detox/installer-mac.sh | bash
# Télécharge l'application construite avec detox/construire.sh, vérifie son empreinte, puis la met dans /Applications.
# L'application n'est pas signée avec un certificat Apple : l'empreinte ci-dessous garantit que le fichier est bien le nôtre.
# Rien n'est lancé en administrateur. Tes réglages (~/.detox-ia) sont gardés.
set -euo pipefail
VERSION="mac-v1.0.0"
EMPREINTE="cbc29d6e316d06e659d01222ec9dfaa13bbfb5597ba6b8112cbd6faacb37971f"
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
  curl -fL --retry 3 --progress-bar -o "$travail/app.zip" "$ADRESSE" || arret "le téléchargement a échoué. Vérifie ta connexion, puis relance la commande."
  echo "2/3 Vérification du fichier"
  [[ "$(shasum -a 256 "$travail/app.zip" | cut -d' ' -f1)" == "$EMPREINTE" ]] || arret "le fichier reçu est incomplet ou modifié. Rien n'a été installé."
  ditto -x -k "$travail/app.zip" "$travail/contenu"
  echo "3/3 Installation"
  bash "$travail/contenu/Detox-IA/detox/installer.sh" "$travail/contenu/Detox-IA/Détox IA.app" >/dev/null || arret "la copie dans $applications a échoué."
  echo "Détox IA est installée. Ouvre-la depuis le dossier Applications."
  command -v opencode >/dev/null || [[ -x "$HOME/.opencode/bin/opencode" ]] || echo "Il manque OpenCode, que l'application utilise. Installe-le et mets ta clé avec https://detoxai.tools-cl.com/documentation"
}
# Tout est dans une fonction : si le téléchargement de ce script est coupé, rien ne s'exécute à moitié.
installer
