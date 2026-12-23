// Remplace la marque d'origine par Détox IA dans une application déjà compilée.
// Usage : node detox/marque.mjs <dossier dist-electron> <dossier de l'interface>
// Fait après la compilation : les traductions sont repérées par l'empreinte du texte d'origine, qui doit rester intacte dans les sources.
import * as FS from "node:fs";
import * as Path from "node:path";
import { fileURLToPath } from "node:url";

const [bureau, interfaceWeb] = process.argv.slice(2);
if (!bureau || !interfaceWeb) throw new Error("usage : marque.mjs <dist-electron> <interface>");
const ici = Path.dirname(fileURLToPath(import.meta.url));
const NOM = "Détox IA";

function modifier(fichier, action) {
  const chemin = Path.join(bureau, fichier);
  const avant = FS.readFileSync(chemin, "utf8");
  const apres = action(avant);
  if (apres === avant) throw new Error(`${fichier} : rien n'a changé`);
  FS.writeFileSync(chemin, apres);
}
function unSeul(texte, de, vers) {
  const n = texte.split(de).length - 1;
  if (n !== 1) throw new Error(`attendu une fois, trouvé ${n} : ${de}`);
  return texte.replace(de, () => vers);
}
const renommer = (t) =>
  t.replaceAll("T3-Code-", `${NOM}-`).replaceAll("T3 Code", NOM).replaceAll("T3-Code", NOM);

// Données dans ~/.detox-ia, pas de mise à jour automatique (elle remettrait l'application d'origine), pas de statistiques envoyées.
modifier("boot.cjs", (t) =>
  [
    "process.env.T3CODE_HOME = require('node:path').join(require('node:os').homedir(), '.detox-ia');",
    "process.env.T3CODE_DISABLE_AUTO_UPDATE = 'true';",
    "process.env.T3CODE_TELEMETRY_ENABLED = 'false';",
    "process.env.DO_NOT_TRACK = '1';",
    'require("./relations.cjs");',
    t,
  ].join("\n"),
);
FS.copyFileSync(Path.join(ici, "desktop/relations.cjs"), Path.join(bureau, "relations.cjs"));
modifier("preload.cjs", (t) => FS.readFileSync(Path.join(ici, "desktop/preload-subchat.cjs"), "utf8") + t);
modifier("main.cjs", (t) => {
  let s = unSeul(t, 'current: "t3code-v2"', 'current: "detox-ia"');
  s = unSeul(s, "yield* electronApp.setName(`${environment.branding.baseName} ${environment.branding.stageLabel}`);", `yield* electronApp.setName("${NOM}");`);
  s = unSeul(s, "displayName: `${APP_BASE_NAME} (${stageLabel})`", "displayName: APP_BASE_NAME");
  return renommer(s);
});

// Autres fichiers du bureau et serveur interne : seul le nom affiché change, jamais les identifiants (t3code, @t3tools…).
const serveur = Path.resolve(interfaceWeb, "..");
let n = 0;
for (const [racine, motif] of [[bureau, /\.cjs$/], [serveur, /\.(mjs|cjs|js|html|json|webmanifest)$/]]) {
  for (const f of FS.readdirSync(racine, { recursive: true })) {
    const chemin = Path.join(racine, f);
    if (!motif.test(f) || !FS.statSync(chemin).isFile()) continue;
    const avant = FS.readFileSync(chemin, "utf8");
    const apres = renommer(avant);
    if (apres !== avant) { FS.writeFileSync(chemin, apres); n++; }
  }
}
console.log(`marque remplacée dans ${n} fichiers`);
