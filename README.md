# Détox IA, application pour ordinateur

Tes projets, tes discussions et tes modèles dans une seule fenêtre. L'application travaille avec OpenCode et ta clé Détox IA.

> **Version non officielle.** Détox IA est basée sur le code source de T3 Code et sur les modifications d'interface de Melvynx. Elle n'est ni affiliée à T3 Tools, Inc., ni approuvée ou maintenue par cette société. Détails dans [detox/MENTIONS.md](detox/MENTIONS.md).

## Installer sur un Mac

Il faut un Mac avec une puce Apple (M1 ou plus récente) et 3 Go libres. Colle cette ligne dans le Terminal :

```bash
curl -fsSL https://raw.githubusercontent.com/rosby17/detox-ia-app/main/detox/installer-mac.sh | bash
```

La commande télécharge l'application, vérifie son empreinte SHA-256 et la met dans Applications. Tu peux lire le script avant de le lancer : [detox/installer-mac.sh](detox/installer-mac.sh). Ni compte GitHub ni Node.js ne sont nécessaires.

L'application n'est pas signée avec un certificat Apple. Si tu télécharges le fichier zip depuis ton navigateur au lieu d'utiliser la commande, macOS peut refuser de l'ouvrir.

Il te faut aussi OpenCode et ta clé : la marche à suivre est sur https://detoxai.tools-cl.com/documentation

## Supprimer l'application

Mets « Détox IA » à la corbeille depuis Applications. Tes réglages sont dans le dossier `.detox-ia` de ton dossier personnel.

## Construire à partir du code

Il faut Node.js 22 ou plus récent, et l'application officielle T3 Code dans la version indiquée par `detox/BASE` (fichier zip pour Mac arm64).

```bash
npx -y pnpm install --frozen-lockfile --filter . --filter "@t3tools/web..."
npx -y pnpm --filter @t3tools/web build
detox/construire.sh T3-Code-arm64.zip sortie
detox/installer.sh "sortie/Détox IA.app"
```

Les applications mobiles, le site et les logos du projet d'origine ne sont pas repris ici : ils sont dans https://github.com/pingdotgg/t3code

## Licence

Code sous licence MIT, Copyright (c) 2026 T3 Tools Inc. : voir [LICENSE](LICENSE). Les noms et logos T3 appartiennent à T3 Tools, Inc. et ne sont pas couverts par cette licence.
