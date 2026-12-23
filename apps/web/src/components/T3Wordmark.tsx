import type { SVGProps } from "react";

/** Logo Détox IA. Le nom du composant est gardé pour que les mises à jour du projet d'origine passent sans conflit. */
export function T3Wordmark(props: SVGProps<SVGSVGElement>) {
  return (
    <svg {...props} viewBox="0 0 512 512" xmlns="http://www.w3.org/2000/svg">
      <image href="/icon-192x192.png" width="512" height="512" />
    </svg>
  );
}
